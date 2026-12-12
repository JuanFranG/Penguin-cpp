"""Real Wine process ownership: stop descendants, preserve unrelated programs and normal exits."""
import argparse
import json
import os
from pathlib import Path
import re
import select
import signal
import subprocess
import tempfile
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
parser = argparse.ArgumentParser()
parser.add_argument('--toolchain', required=True)
parser.add_argument('--runner', required=True)
parser.add_argument('--output', required=True)
args = parser.parse_args()
bin_dir = Path(args.toolchain) / 'bin'
wine = str(Path(args.runner).resolve())
# Keep the launcher's sibling server path even if wine is a wrapper/symlink.
server = str(Path(args.runner).absolute().with_name('wineserver'))
results = []

with tempfile.TemporaryDirectory(prefix='penguin-process-lifetime-') as temporary:
    directory = Path(temporary)
    exe = directory / 'process lifetime.exe'
    obj = directory / 'startup.o'
    subprocess.run([str(bin_dir / 'x86_64-w64-mingw32-clang'), '-std=c11', '-Wall', '-Wextra', '-Werror',
                    '-c', str(ROOT / 'Compat/windows/console-startup.c'), '-o', str(obj)], check=True)
    subprocess.run([str(bin_dir / 'x86_64-w64-mingw32-clang++'), '-std=c++17', '-Wall', '-Wextra', '-Werror',
                    '-static', str(HERE / 'process_lifetime.cpp'), str(obj), '-Wl,--wrap=system', '-o', str(exe)], check=True)
    base = dict(os.environ, WINEPREFIX=str(directory / 'prefix'), WINEDEBUG='-all', WINEDLLOVERRIDES='mscoree,mshtml=')
    processes = []

    def launch(mode, managed=True):
        env = dict(base, PENGUIN_MANAGED_RUN='1' if managed else '0')
        process = subprocess.Popen([wine, str(exe), mode], env=env, stdout=subprocess.PIPE,
                                   stderr=subprocess.STDOUT, start_new_session=True)
        processes.append(process)
        return process

    def read_until(process, pattern, timeout=60):
        output = b''
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            if select.select([process.stdout], [], [], .1)[0]:
                block = os.read(process.stdout.fileno(), 8192)
                if not block:
                    break
                output += block
                found = re.search(pattern, output)
                if found:
                    return found
        raise AssertionError('Missing process marker: ' + repr(output))

    def query(mode, pid):
        return subprocess.run([wine, str(exe), mode, str(pid)], env=base,
                              capture_output=True, timeout=20)

    def alive(pid):
        return query('alive', pid).returncode == 0

    def check(value, name):
        assert value, name
        results.append(name)
        print('[OK]', name, flush=True)

    try:
        # Ensure the server is already running before the test process launches.
        # Its unrelated control process must survive every scoped stop.
        control = launch('hold')
        control_id = int(read_until(control, rb'READY (\d+) JOB 1')[1])
        for managed, stop, group in [(False, signal.SIGKILL, False), (True, signal.SIGKILL, False),
                                     (True, signal.SIGTERM, False), (True, signal.SIGTERM, True)]:
            parent = launch('parent', managed)
            root = read_until(parent, rb'READY (\d+) JOB ([01])[\s\S]*READY (\d+) JOB ([01])', timeout=30)
            parent_id, child_id = int(root[1]), int(root[3])
            check(bool(int(root[2])) == managed, 'job opt-in matches the launch environment')
            snapshot = query('descendants', parent_id)
            descendants = [int(pid) for pid in re.findall(rb'DESC (\d+)', snapshot.stdout)]
            check(child_id in descendants and len(descendants) >= 2, 'system launches cmd and a running Windows grandchild')
            if group:
                os.killpg(parent.pid, stop)
            else:
                os.kill(parent.pid, stop)
            parent.wait(timeout=10)
            if managed:
                deadline = time.monotonic() + 8
                while time.monotonic() < deadline and any(alive(pid) for pid in descendants):
                    time.sleep(.1)
                check(not any(alive(pid) for pid in descendants), 'stopping the managed parent retires every Windows descendant: ' + str(stop) + (' group' if group else ' parent'))
            else:
                check(alive(child_id), 'baseline reproduces an orphan when management is disabled')
                for pid in reversed(descendants):
                    query('terminate', pid)
            check(control.poll() is None and alive(control_id), 'unrelated program in the same prefix remains alive')

        parent = launch('normal')
        spawned = int(read_until(parent, rb'SPAWN (\d+)')[1])
        check(parent.wait(timeout=10) == 0, 'managed program exits normally')
        check(alive(spawned), 'normal exit preserves its intentional background child')
        query('terminate', spawned)
        check(control.poll() is None and alive(control_id), 'normal exit also preserves the unrelated control')
    finally:
        # This prefix was created by this test, never supplied by the user.
        subprocess.run([server, '-k'], env=base, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15)
        subprocess.run([server, '-w'], env=base, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15)
        for process in processes:
            if process.poll() is None:
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    os.killpg(process.pid, signal.SIGKILL)
                    process.wait()
            process.stdout.close()
Path(args.output).write_text(json.dumps(dict(checks=results, passed=len(results)), indent=2) + '\n')
