#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Run the native conio.h and system() in a small terminal emulator, and graphics.h
with the cases of the Windows matrix.

build-library.sh, and build-graphics.sh for graphics.h, must have run. CXX and CC
choose the compilers. Windows are only simulated; with PENGUIN_NATIVE_WINDOWS=1 they
open on the screen. Names of cases (console, graphics) run only those."""
import fcntl, os, pty, re, select, shlex, signal, struct, subprocess, sys, tarfile, tempfile, termios, time
from pathlib import Path
from screen_expected import EXPECTED

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
MATRIX = ROOT / 'Source/Tests/WindowsCompatMatrix/cases'
COLUMNS, ROWS = 40, 12


def style_of(attribute):
    """A Borland attribute as the colors that console.c sends"""
    order = (0, 4, 2, 6, 1, 5, 3, 7)
    code = lambda color: (90 if color & 8 else 30) + order[color & 7]
    return f'{code(attribute & 15)};{code(attribute >> 4) + 10}'


class Terminal:
    """What the programs use of a terminal: position, colors, erasing, lines."""
    def __init__(self):
        self.cells = [[(' ', '')] * COLUMNS for _ in range(ROWS)]
        self.x = self.y = 0
        self.style, self.top, self.bottom, self.pending, self.wrap = '', 0, ROWS - 1, '', False
        self.snapshots, self.title, self.written = {}, '', ''

    def scroll(self, top, bottom, down):
        del self.cells[bottom if down else top]
        self.cells.insert(top if down else bottom, [(' ', self.style)] * COLUMNS)

    def feed(self, text):
        """Returns what a terminal would answer."""
        answer, text, self.pending = '', self.pending + text, ''
        while text:
            m = re.match(r'\x1b\[([?0-9;]*)( ?)([A-Za-z])|\x1b\]([^\x07\x1b]*)\x07', text)
            if not m:
                if text[0] == '\x1b':
                    if len(text) > 64:
                        raise AssertionError('unknown sequence ' + repr(text[:20]))
                    self.pending = text
                    break
                self.put(text[0]); text = text[1:]
                continue
            text = text[m.end():]
            if m[4] is not None:
                kind, _, value = m[4].partition(';')
                if kind == '9': self.snapshots[value] = [''.join(c for c, _ in row).rstrip() for row in self.cells], [list(r) for r in self.cells]
                else: self.title = value
                continue
            numbers = [int(n) if n.isdigit() else 0 for n in m[1].strip('?').split(';')]
            first, final = numbers[0], m[3]
            if final == 'H': self.y, self.x = min(max(first, 1), ROWS) - 1, min(max((numbers + [1])[1], 1), COLUMNS) - 1
            elif final == 'm': self.style = '' if first == 0 and len(numbers) == 1 else ';'.join(map(str, numbers[1:]))
            elif final == 'n': answer += f'\x1b[{self.y + 1};{self.x + 1}R'
            elif final == 'J':
                if first == 0: self.cells[self.y][self.x:] = [(' ', self.style)] * (COLUMNS - self.x)
                for y in range(0 if first else self.y + 1, ROWS): self.cells[y] = [(' ', self.style)] * COLUMNS
            elif final == 'K': self.cells[self.y][self.x:] = [(' ', self.style)] * (COLUMNS - self.x)
            elif final in 'LM': self.scroll(self.y, self.bottom, final == 'L')
            elif final == 'r': self.top, self.bottom, self.x, self.y = max(first, 1) - 1, ((numbers + [ROWS])[1] or ROWS) - 1, 0, 0
            elif final not in 'hlq': raise AssertionError('unexpected CSI ' + m[0][1:])
            self.wrap = False
        return answer

    def put(self, c):
        self.written += c
        if c == '\n':
            if self.y == self.bottom: self.scroll(self.top, self.bottom, False)
            else: self.y = min(self.y + 1, ROWS - 1)
        elif c == '\r': self.x = 0
        elif c == '\b': self.x = max(self.x - 1, 0)
        elif c >= ' ':
            if self.wrap: self.wrap = False; self.x = 0; self.put('\n'); self.written = self.written[:-1]
            self.cells[self.y][self.x] = (c, self.style)
            if self.x == COLUMNS - 1: self.wrap = True
            else: self.x += 1
            return
        self.wrap = False


def run(program, inputs=(), folder=None, stop=None, arguments=()):
    pid, master = pty.fork()
    if pid == 0:
        os.chdir(folder)
        os.environ.update(TERM='xterm-256color', LANG='en_US.UTF-8', LC_ALL='')
        if not os.environ.get('PENGUIN_NATIVE_WINDOWS'): os.environ['SDL_VIDEODRIVER'] = 'dummy'
        os.execv(program, [str(program), *arguments])
    fcntl.ioctl(master, termios.TIOCSWINSZ, struct.pack('HHHH', ROWS, COLUMNS, 0, 0))
    before = termios.tcgetattr(master)
    screen, answered, data, deadline = Terminal(), set(), b'', time.monotonic() + 25
    inputs = dict(inputs)
    while time.monotonic() < deadline:
        if select.select([master], [], [], .05)[0]:
            try: block = os.read(master, 65536)
            except OSError: block = b''
            if not block: break
            data += block
            try: text = data.decode(); data = b''
            except UnicodeDecodeError as error: text = data[:error.start].decode(); data = data[error.start:]
            reply = screen.feed(text)
            if reply: os.write(master, reply.encode())
        for tag in re.findall(r'WAIT_INPUT (\w+)', screen.written):
            if tag in inputs and tag not in answered:
                answered.add(tag); time.sleep(.25)
                for part in inputs[tag] if isinstance(inputs[tag], list) else [inputs[tag]]:
                    os.write(master, part.encode()); time.sleep(.06)
        if stop and stop in screen.written: time.sleep(.3); os.kill(pid, signal.SIGTERM); stop = None
    else:
        os.kill(pid, signal.SIGKILL); screen.written += '\nTIMEOUT'
    try: after = termios.tcgetattr(master)
    except termios.error: after = before # macOS closes it with the program
    status = os.waitpid(pid, 0)[1]
    os.close(master)
    return screen, status, before == after


failures = total = 0
def check(name, ok, detail=''):
    global failures, total
    total += 1
    if not ok: failures += 1
    if not ok: print('FAIL', name, detail, flush=True)


with tempfile.TemporaryDirectory(prefix='penguin-native-') as temp:
    temp = Path(temp)
    def build(source, *extra):
        cpp = source.suffix == '.cpp'
        program = temp / source.stem
        command = shlex.split(os.environ.get('CXX' if cpp else 'CC', 'c++' if cpp else 'cc'))
        command += ['-std=c++17' if cpp else '-std=c99', '-Wall', '-Wextra', '-Werror', '-Wno-unused-function', '-I' + str(MATRIX),
                    '-I' + str(HERE.parent / 'include'), str(source), *extra, str(HERE.parent / 'lib/libpenguin-native.a'), '-lpthread', '-o', str(program)]
        subprocess.run(command, check=True)
        return program
    def case(name, source, *extra, code=0, **options):
        screen, status, restored = run(build(source, *extra), folder=temp, **options)
        for m in re.finditer(r'CHECK (\S+) (PASS|FAIL) ?([^\n]*)', screen.written): check(m[1], m[2] == 'PASS', m[3])
        check(name + '.finished', 'CASE_DONE failures=0' in screen.written and os.waitstatus_to_exitcode(status) == code, f'status {status}\n' + screen.written[-600:])
        check(name + '.terminal_restored', restored)
        return screen

    def console():
        case('keyboard', HERE / 'keyboard.cpp', inputs={
            'letter': 'a', 'escape': '\x1b', 'number': '42\r', 'after_cin': 'k', 'line': 'hola mundo\r', 'after_kbhit': 'otra\r',
            'special': ['\x1b[A', '\x1b[B', '\x1b[C', '\x1b[D', '\x1bOA', '\x1b[1;5C', '\x1bOP', '\x1b[15~', '\x1b[23~', '\x1b[3~', '\x1b[5~', '\x1b[H', '\r', '\x7f'],
            'echo': 'e', 'cgets': 'abñ\x7fXYZW\r'})
        case('scan', MATRIX / 'conio_scan.cpp', inputs={'scan': '42\r', 'many': '24/12\r2.5 hola x 9000000000\r', 'next': '3 4 abc\r1234\r56\b7\rz'})
        case('user_code', HERE / 'user_code.cpp')

        screen = case('screen', HERE / 'screen.cpp', inputs={'password': 'secreto\r'})
        for name, (expected, colors) in EXPECTED.items():
            rows, cells = screen.snapshots.get(name, ([], []))
            check('screen.' + name, rows == expected + [''] * (ROWS - len(expected)), repr([r for r in rows if r]))
            for x, y, attribute in colors: check(f'screen.{name}.color', cells and cells[y - 1][x - 1][1] == style_of(attribute), repr(cells and cells[y - 1][x - 1]))

        screen = case('system', HERE / 'system.c', inputs={
            'pause': 'x', 'quiet': 'x', 'arrow': '\x1b[A', 'compound': 'x', 'number': '42\r'})
        check('system.order', 'no newlinePress any key to continue' in screen.written)
        check('system.window_title', screen.title == 'Mi programa')

        # Stopped in the middle, as the IDE does: the terminal is left as it was
        for source, tag in ((HERE / 'keyboard.cpp', 'letter'), (HERE / 'system.c', 'pause')):
            screen, status, restored = run(build(source), folder=temp, stop='WAIT_INPUT ' + tag)
            check('stopped.' + source.stem, status == signal.SIGTERM and restored, f'status {status}, restored {restored}')

    def graphics():
        # SDL's headers, for the tests that look at the window from outside
        with tarfile.open(ROOT / 'build/native-sources/SDL3-3.4.22.tar.gz') as sources:
            sources.extractall(temp, [m for m in sources if '/include/SDL3/' in m.name], filter='data')
        library = [str(HERE.parent / 'lib/libpenguin-graphics.a')]
        library += ['-Wl,-e,_penguin_entry'] if sys.platform == 'darwin' else ['-lm', '-ldl']
        looking = ['-Wno-deprecated-declarations', '-Wno-unused-parameter', '-I' + str(HERE / 'windows'), '-isystem', str(next(temp.glob('SDL3*')) / 'include')]
        case('graphics', MATRIX / 'graphics.cpp', str(MATRIX / 'graphics_other.cpp'), *looking, *library)
        case('graphics_more', MATRIX / 'graphics_more.cpp', *looking, *library)
        case('graphics_c', MATRIX / 'graphics_c.c', '-I' + str(HERE / 'windows'), *library)
        for file in (HERE / 'images').glob('image.*'): (temp / file.name).write_bytes(file.read_bytes())
        screen = case('graphics_native', HERE / 'graphics_native.cpp', *library, code=5, arguments=('uno', 'dos tres'), inputs={'number': '42\r', 'other': '7\r'})
        pdf = (temp / 'print.pdf').read_bytes()
        check('native.print_page', b'q 288.00 0 0 216.00 72.00 482.00 cm' in pdf and b'/Width 400/Height 300' in pdf and pdf.endswith(b'%%EOF\n'), pdf[-900:-300])
        check('native.print_title', 'Dibujo de ñandú'.encode('utf-16-be').hex().upper().encode() in pdf)
        offset = int(pdf.split(b'startxref\n')[1].split()[0])
        check('native.print_index', pdf[offset:offset + 4] == b'xref' and all(pdf[int(pdf[offset + 9 + 20 * i:offset + 19 + 20 * i]):].startswith(b'%d 0 obj' % i) for i in range(1, 8)))
        check('native.global_destructors', 'GLOBAL_DESTROYED' in screen.written)

    chosen = sys.argv[1:] or ['console', 'graphics']
    if 'graphics' in chosen:
        graphics()
    if 'console' in chosen:
        console()
print(f'{"FAIL" if failures else "OK"}: {total - failures} of {total} native conio.h, system() and graphics.h checks')
sys.exit(bool(failures))
