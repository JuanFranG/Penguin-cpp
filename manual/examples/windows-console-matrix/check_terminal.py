"""Check the real Windows executable in a private Unix PTY; no user's terminal is changed."""
import argparse
import fcntl
import json
import os
from pathlib import Path
import pty
import re
import select
import signal
import struct
import subprocess
import tempfile
import termios
import time

parser = argparse.ArgumentParser()
parser.add_argument('--runner', required=True)
parser.add_argument('--prefix', required=True, help='Dedicated disposable Wine prefix')
parser.add_argument('--program', required=True)
parser.add_argument('--helper', required=True, help='Built Source/Tests/WindowsGameTest/build/consolecommand')
parser.add_argument('--output', required=True)
args = parser.parse_args()
command = json.loads(subprocess.check_output([
    args.helper, args.runner, args.prefix, args.program], text=True))

with tempfile.TemporaryDirectory(prefix='penguin-matrix-pty-') as temporary:
    before = Path(temporary) / 'before'
    after = Path(temporary) / 'after'
    command = ['/bin/sh', '-c',
        'stty -g > "$MATRIX_BEFORE"; "$@"; status=$?; stty -g > "$MATRIX_AFTER"; exit "$status"',
        'matrix-test', *command]
    master, slave = pty.openpty()
    fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack('HHHH', 30, 100, 0, 0))
    env = dict(os.environ, TERM='xterm-256color', MATRIX_BEFORE=str(before), MATRIX_AFTER=str(after))

    def own_terminal():
        os.setsid()
        fcntl.ioctl(0, termios.TIOCSCTTY, 0)

    process = subprocess.Popen(command, stdin=slave, stdout=slave, stderr=slave,
        env=env, preexec_fn=own_terminal)
    os.close(slave)
    output = bytearray()
    def visible(data):
        value = data.decode('utf-8', errors='strict')
        value = re.sub(r'\x1b\[(\d*)C', lambda m: ' ' * int(m[1] or 1), value)
        return re.sub(r'\x1b\[[0-?]*[ -/]*[@-~]', '', value).replace('\r', '')
    steps = [('MODE: UNICODE', b'1 '), ('MODE: ASCII', b'2w'),
             ('MODE: UNICODE', b'3d'), ('MODE: CP437', b'q')]
    stage = 0
    boundary = 0
    last_key = 0.
    try:
        deadline = time.monotonic() + 45
        while time.monotonic() < deadline:
            if select.select([master], [], [], .1)[0]:
                try:
                    data = os.read(master, 65536)
                except OSError:
                    break
                if not data:
                    break
                output.extend(data)
                plain = visible(output)
                if stage < len(steps) and time.monotonic() - last_key > .25:
                    expected, keys = steps[stage]
                    if expected in plain[boundary:] and ('PLAYING' in plain[boundary:] or stage == 0):
                        os.write(master, keys)
                        boundary = len(plain)
                        last_key = time.monotonic()
                        stage += 1
            elif process.poll() is not None:
                break
        assert process.wait(timeout=3) == 0, 'Windows matrix game failed'
        decoded = output.decode('utf-8', errors='strict')
        plain = visible(output)
        assert stage == len(steps), 'Keyboard-driven mode switches were not all observed'
        Path(args.output).write_bytes(output)
        for expected in ('MODE: ASCII', 'MODE: UNICODE', 'MODE: CP437',
                         'ASCII: ABC xyz 0123456789 !? # @ *',
                         'Español: áéíóú ñ', '┌' + '─' * 38 + '┐',
                         '└' + '─' * 38 + '┘', '█', '#' * 40, 'Game closed. Console settings restored.'):
            assert expected in plain, 'Wrong or missing terminal characters: ' + repr(expected)
        headers = list(re.finditer(r'MODE: (ASCII|UNICODE|CP437)', plain))
        for name in ('ASCII', 'UNICODE', 'CP437'):
            frames = [plain[h.start():headers[i+1].start() if i+1<len(headers) else len(plain)]
                      for i, h in enumerate(headers) if h[1] == name]
            border = '#' * 40 if name == 'ASCII' else '┌' + '─' * 38 + '┐'
            assert any(border in frame for frame in frames), 'Corrupt matrix in mode ' + name
        assert b'\x1b[96m' in output and b'\x1b[0m' in output, 'Cyan or terminal style reset missing'
        def stable_mode(value):
            # BSD PENDIN is pending input queue state, not a terminal setting.
            return re.sub(r'lflag=([0-9a-f]+)', lambda m: 'lflag=' +
                format(int(m[1], 16) & ~getattr(termios, 'PENDIN', 0), 'x'), value.strip())
        assert stable_mode(before.read_text()) == stable_mode(after.read_text()), 'Terminal mode was not restored'
        print('PASS: real keyboard input, ASCII/Unicode/CP437 matrices, accents, colors, UTF-8 and terminal restoration')
    finally:
        Path(args.output).write_bytes(output)
        if process.poll() is None:
            os.killpg(process.pid, signal.SIGTERM)
            try:
                process.wait(timeout=2)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()
        os.close(master)
