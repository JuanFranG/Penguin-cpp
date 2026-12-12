"""Windows compatibility matrix: compile each case as the IDE does for a standalone
file, run it under the private Wine runtime in a 120x40 PTY and record every CHECK.

Usage:
  run.py --toolchain DIR --runner WINE --prefix DISPOSABLE_PREFIX [--label NAME] [cases...]

The IDE command it mirrors (Source/Compiler.pas, ConfigureWindowsGameCompiler and
ConsoleCompileCommand; Source/WindowsGameCore.pas, WindowsRuntimeCommand and
WrapWindowsConsoleCommand):
  clang -std=c11 -c Compat/windows/console-startup.c -DPENGUIN_CONSOLE_CP=65001
  clang++ CASE.cpp -I Compat/common/include -static  (+ startup object) -Wl,--wrap=system -lgdi32 -lwinmm -lws2_32
  env WINEPREFIX=... WINEDEBUG=-all WINEDLLOVERRIDES=mscoree,mshtml= wine CASE.exe
The Windows profile includes GDI, WinMM and Winsock import libraries. A case
that needs further libraries is reported separately and retried with them.
Never point --prefix at a user's Wine environment.
"""
import argparse, errno, fcntl, json, os, platform, pty, re, select, shutil, signal
import struct, subprocess, termios, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]

# expect: 'run' must compile and pass; 'compile_fail' documents a known gap.
CASES = {
    'stdlib':        dict(inputs={'numbers': '7 2.5 niño\r'}),
    # pause empties pending input first, so its key goes after the prompt.
    'console':       dict(prompts={'Press any key': '\r'}),
    'conio':         dict(inputs={'letter': 'a', 'arrow_up': '\x1b[A', 'enter': '\r', 'line': 'hola mundo\r',
                                 'echo': 'e'}),
    'conio_cgets':   dict(inputs={'cgets': 'hello\r'}),
    'conio_scan':    dict(inputs={'scan': '42\r'},
                          runtime_gap='unimplemented function ucrtbase.dll.__conio_common_vcscanf'),
    'time':          dict(),
    'files':         dict(),
    'threads':       dict(),
    'registry':      dict(),
    'gui':           dict(libs=['-lgdi32']),
    'sound':         dict(libs=['-lwinmm']),
    'winsock':       dict(libs=['-lws2_32']),
    # pause>nul prints nothing, so the key follows the case's own marker.
    'system_cmd':    dict(prompts={'QUIET_PAUSE_NOW': 'x'}),
    'graphics':      dict(expect='compile_fail'),
    # Own gotoxy/clrscr and RED/GREEN with <conio.h> must keep compiling.
    'conio_user_code': dict(),
    'borland_conio': dict(),
    'borland_conio_c': dict(),
}

# Same shell wrapper as WrapWindowsConsoleCommand (keep both in sync).
IDE_CONSOLE_WRAPPER = (
    'saved=$(stty -g 2>/dev/null) || saved=; '
    'restore() { printf "\\033[0m"; if [ -n "$saved" ]; then stty "$saved" 2>/dev/null; fi; }; '
    "trap restore EXIT; trap 'exit 130' INT; trap 'exit 143' TERM; "
    'if [ -n "$saved" ]; then stty raw -echo 2>/dev/null || exit 1; fi; '
    '"$@"; code=$?; exit "$code"')


def visible_text(data):
    text = data.decode('utf-8', errors='replace')
    text = re.sub(r'\x1b\[(\d*)C', lambda m: ' ' * int(m[1] or 1), text)
    return re.sub(r'\x1b\[[0-?]*[ -/]*[@-~]', '', text).replace('\r', '')


def compile_case(name, cc, cxx, startup, out_dir, extra_libs):
    exe = out_dir / (name + '.exe')
    source = HERE / 'cases' / (name + '.cpp')
    compiler = cxx
    if not source.is_file():
        source = source.with_suffix('.c')
        compiler = cc
    cmd = [compiler, str(source), '-I' + str(ROOT / 'Compat/windows/include'), '-I' + str(ROOT / 'Compat/common/include'),
           '-static', str(startup), '-Wl,--wrap=system', '-lgdi32', '-lwinmm', '-lws2_32', *extra_libs, '-o', str(exe)]
    r = subprocess.run(cmd, capture_output=True, text=True)
    return exe, r.returncode, (r.stdout + r.stderr).strip()


def run_case(exe, runner, prefix, inputs, prompts, timeout):
    env = dict(os.environ, TERM='xterm-256color')
    wine = ['/usr/bin/env', 'WINEPREFIX=' + prefix, 'WINEDEBUG=-all', 'WINEDLLOVERRIDES=mscoree,mshtml=', 'PENGUIN_MANAGED_RUN=1', runner, str(exe)]
    command = ['/bin/sh', '-c', IDE_CONSOLE_WRAPPER, 'penguin-windows-console', *wine]
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack('HHHH', 40, 120, 0, 0))

    def own_terminal():
        os.setsid()
        fcntl.ioctl(0, termios.TIOCSCTTY, 0)

    process = subprocess.Popen(command, stdin=slave, stdout=slave, stderr=slave, env=env,
                               cwd=str(exe.parent), preexec_fn=own_terminal)
    data, answered, timed_out = b'', set(), False
    pending, prompt_retries = None, 0
    deadline = time.monotonic() + timeout
    try:
        while True:
            if time.monotonic() > deadline:
                timed_out = True
                break
            if select.select([master], [], [], .1)[0]:
                try:
                    block = os.read(master, 65536)
                except OSError as error:
                    if error.errno == errno.EIO:
                        break
                    raise
                if not block:
                    break
                data += block
                shown = visible_text(data)
                for tag in re.findall(r'WAIT_INPUT (\w+)', shown):
                    if tag not in answered and tag in inputs:
                        time.sleep(.3)  # let the program reach its read call
                        os.write(master, inputs[tag].encode('utf-8'))
                        answered.add(tag)
                for text, keys in prompts.items():
                    if text not in answered and text in shown:
                        time.sleep(.3)
                        os.write(master, keys.encode('utf-8'))
                        answered.add(text)
                        pending = (keys, len(data), time.monotonic(), 1)
            # A prompt that shows no reaction gets the key again, as a user would press it.
            if pending and len(data) == pending[1] and time.monotonic() - pending[2] > 1.5 and pending[3] < 5:
                os.write(master, pending[0].encode('utf-8'))
                pending = (pending[0], len(data), time.monotonic(), pending[3] + 1)
                prompt_retries += 1
            if process.poll() is not None and not select.select([master], [], [], .05)[0]:
                break
    finally:
        if process.poll() is None:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except (ProcessLookupError, PermissionError):  # group already gone (macOS reports EPERM)
                process.kill()
            process.wait()
        os.close(master)
        os.close(slave)
    return process.returncode, data, timed_out, prompt_retries


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--toolchain', required=True)
    parser.add_argument('--runner', required=True)
    parser.add_argument('--prefix', required=True)
    parser.add_argument('--label', default=platform.system().lower() + '-' + platform.machine())
    parser.add_argument('--timeout', type=float, default=90)
    parser.add_argument('cases', nargs='*')
    args = parser.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]*', args.label):
        raise SystemExit('label must be a single test name, without directory components')
    requested_prefix = Path(args.prefix).expanduser()
    prefix_path = requested_prefix.resolve()
    if requested_prefix.is_symlink() or prefix_path in (Path(prefix_path.anchor), Path.home().resolve(), (Path.home() / '.wine').resolve()):
        raise SystemExit('refusing to use the user Wine environment or a symlink as the test prefix')
    marker = prefix_path / '.penguin-compat-matrix-test'
    if prefix_path.exists() and (not prefix_path.is_dir() or (any(prefix_path.iterdir()) and not marker.is_file())):
        raise SystemExit('prefix is not empty or owned by this test; use a new disposable folder')
    prefix_path.mkdir(parents=True, exist_ok=True)
    marker.touch()
    prefix = str(prefix_path)
    bin_dir = Path(args.toolchain) / 'bin' if (Path(args.toolchain) / 'bin').is_dir() else Path(args.toolchain)
    cc, cxx = str(bin_dir / 'x86_64-w64-mingw32-clang'), str(bin_dir / 'x86_64-w64-mingw32-clang++')
    out_dir = HERE / 'build' / args.label
    shutil.rmtree(out_dir, ignore_errors=True)
    out_dir.mkdir(parents=True)
    startup = out_dir / 'console-startup.o'
    subprocess.run([cc, '-std=c11', '-c', str(ROOT / 'Compat/windows/console-startup.c'),
                    '-DPENGUIN_CONSOLE_CP=65001', '-o', str(startup)], check=True)

    results = []
    for name in args.cases or CASES:
        meta = CASES[name]
        expect = meta.get('expect', 'run')
        row = dict(case=name, expect=expect, extra_libs_needed=[], checks=[], info=[])
        exe, code, log = compile_case(name, cc, cxx, startup, out_dir, [])
        if code != 0 and meta.get('libs'):
            first_error = log
            exe, code, log = compile_case(name, cc, cxx, startup, out_dir, meta['libs'])
            if code == 0:
                row['extra_libs_needed'] = meta['libs']
                row['ide_link_error'] = [l for l in first_error.splitlines() if 'undefined' in l][:3] or first_error.splitlines()[-3:]
        row['compiled'] = code == 0
        if code != 0:
            row['compile_log'] = log.splitlines()[:6]
            row['status'] = 'expected_compile_fail' if expect == 'compile_fail' else 'compile_fail'
            results.append(row)
            print(f'[{row["status"]}] {name}: {row["compile_log"][0] if row["compile_log"] else ""}', flush=True)
            continue
        if expect == 'compile_fail':
            row['status'] = 'unexpectedly_compiled'
        rc, data, timed_out, retries = run_case(exe, args.runner, prefix, meta.get('inputs', {}), meta.get('prompts', {}), args.timeout)
        (out_dir / (name + '.log')).write_bytes(data)
        text = visible_text(data)
        for m in re.finditer(r'CHECK (\S+) (PASS|FAIL) ?(.*)', text):
            row['checks'].append(dict(id=m[1], result=m[2], detail=m[3].strip()))
        row['info'] = re.findall(r'INFO (.*)', text)
        row['exit_code'], row['timed_out'], row['prompt_key_resent'] = rc, timed_out, retries
        row['finished'] = 'CASE_DONE' in text
        failed = [c['id'] for c in row['checks'] if c['result'] == 'FAIL']
        if 'status' not in row:
            row['status'] = 'pass' if row['finished'] and not failed and rc == 0 and not timed_out else 'fail'
        # Wine names the missing entry, then may abort (macOS) or wait in winedbg (Linux).
        if (row['status'] == 'fail' and (rc != 0 or timed_out) and not row['finished']
                and not failed and meta.get('runtime_gap') and meta['runtime_gap'] in text):
            row['status'] = 'known_runtime_gap'
            row['runtime_gap'] = meta['runtime_gap']
        results.append(row)
        extra = f' (needs {" ".join(row["extra_libs_needed"])})' if row['extra_libs_needed'] else ''
        print(f'[{row["status"]}] {name}: {len(row["checks"]) - len(failed)}/{len(row["checks"])} checks{extra}'
              + (f' FAIL: {", ".join(failed)}' if failed else '')
              + (' TIMEOUT' if timed_out else '') + ('' if row['finished'] else ' (did not finish)'), flush=True)

    (out_dir / 'results.json').write_text(json.dumps(dict(label=args.label, results=results), indent=2, ensure_ascii=False))
    print('results:', out_dir / 'results.json')
    return 0 if all(r['status'] in ('pass', 'expected_compile_fail', 'known_runtime_gap') for r in results) else 1


if __name__ == '__main__':
    raise SystemExit(main())
