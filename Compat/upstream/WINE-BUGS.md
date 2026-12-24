# Reports for Wine

Two bugs found while testing classroom programs. Not filed yet: WineHQ Bugzilla needs an account, so a person has to submit them at <https://bugs.winehq.org/enter_bug.cgi?product=Wine>. Remove an entry's workaround when a bundled Wine includes the fix.

## 1. conhost --unix: a wait on the console input handle is not woken by terminal keys

- **Component:** programs (conhost). **Version:** 11.0 (WineHQ, Ubuntu 24.04 amd64); also a Wine/FEX ARM64 build on macOS 26.
- **Summary:** `WaitForSingleObject` on a console input handle never returns when a key arrives from the Unix terminal, until some program makes an input request to the console. `cmd /c pause` hangs.

Steps:

1. In a Unix terminal, not a `wineconsole` window, run `wine cmd /c pause`.
2. Press any key.

Expected: `pause` returns. Actual: it waits forever.

Smaller test (`x86_64-w64-mingw32-gcc wait.c -o wait.exe`, then `wine wait.exe`):

```c
#include <windows.h>
#include <stdio.h>

int main(void)
{
    HANDLE input = GetStdHandle(STD_INPUT_HANDLE);
    DWORD count;

    printf("Press a key now\n");
    fflush(stdout);
    printf("wait: %lu (0 expected)\n", WaitForSingleObject(input, 5000));
    GetNumberOfConsoleInputEvents(input, &count);
    printf("events: %lu (2 expected)\n", count);
    Sleep(1000);
    GetNumberOfConsoleInputEvents(input, &count);
    printf("events a second later: %lu, wait: %lu\n", count, WaitForSingleObject(input, 0));
    return 0;
}
```

Observed when a key is pressed during the first wait, on both systems:

```
wait: 258 (0 expected)
events: 0 (2 expected)
events a second later: 2, wait: 0
```

So the key is not lost, but it is neither queued nor signaled while the program only waits. It appears shortly after the first input request (between 0.1 and 0.5 seconds in our runs). It looks as if conhost did not process terminal input until a client asks for it. This is inferred from behavior; we have not debugged conhost.

Workaround in Penguin cpp: a thread that calls `GetNumberOfConsoleInputEvents` every 30 ms ([console-startup.c](../windows/console-startup.c)).

## 2. ucrtbase: `__conio_common_vcscanf` is not implemented

- **Component:** ucrtbase. **Version:** 11.0.
- **Summary:** programs built with the UCRT that call `cscanf`/`_cscanf` abort with `unimplemented function ucrtbase.dll.__conio_common_vcscanf`.

```c
#include <conio.h>

int main(void)
{
    int number = 0;
    int read = _cscanf("%d", &number);

    _cprintf("\r\nread %d value %d\r\n", read, number);
    return 0;
}
```

Expected: typing `42` and Enter prints `read 1 value 42`. Actual: the program aborts.

Workaround in Penguin cpp: `conio.h` reads the console itself ([conio.h](../windows/include/conio.h)).
