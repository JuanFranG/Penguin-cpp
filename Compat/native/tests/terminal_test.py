# SPDX-License-Identifier: MIT
import errno, os, pty, select, subprocess, sys, termios, time
master, slave = pty.openpty()
original = termios.tcgetattr(slave)
process = subprocess.Popen([sys.argv[1]],stdin=slave,stdout=slave,stderr=slave,close_fds=True)
output = b''
try:
    deadline=time.monotonic()+10
    sent=set()
    while time.monotonic()<deadline:
        if select.select([master],[],[],0.05)[0]:
            try: chunk=os.read(master,4096)
            except OSError as error:
                if error.errno==errno.EIO: break
                raise
            if not chunk: break
            output+=chunk
            for marker, key in [(b'READY 0',b'Q'), (b'ECHO_READY',b'Z'), (b'GETCH_READY',b'R')]:
                if marker in output and marker not in sent:
                    os.write(master,key);sent.add(marker)
        if process.poll() is not None: break
    code=process.wait(timeout=2)
    assert code==0,(code,output)
    assert b'READY 0' in output and b'KEY 81' in output,output
    assert b'ZECHO 90' in output and b'PLAIN 82' in output,output
    for sequence in [b'\x1b[2J\x1b[H', b'\x1b[2;3H', b'\x1b[31m', b'\x1b[44m']:
        assert sequence in output, ('missing console sequence', sequence, output)
    restored=termios.tcgetattr(slave)
    # Darwin sets PENDIN when returning to canonical mode. It is pending
    # input state maintained by the kernel, not a caller-controlled setting.
    pending=getattr(termios,'PENDIN',0)
    expected=list(original);actual=list(restored)
    expected[3]&=~pending;actual[3]&=~pending
    assert actual==expected,('terminal settings were not restored',expected,actual)
    print('PASS: bits/STL, all native conio functions, echo, ANSI cursor/colors, terminal settings restored')
finally:
    if process.poll() is None: process.kill();process.wait()
    os.close(master);os.close(slave)
