/* SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Penguin cpp contributors. See Compat/windows/LICENSE.
 * Keep the C runtime and the Windows console on the same initial code page.
 * This runs once before main; explicit settings made by the program take over.
 */
#include <windows.h>
#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#ifndef PENGUIN_CONSOLE_CP
#define PENGUIN_CONSOLE_CP 65001
#endif
static UINT original_input, original_output;
static HANDLE console_output;
static WORD original_attributes;
static int have_attributes;
static HANDLE managed_job;

/* Only IDE-launched console programs opt in. Windows children may not belong
 * to the Unix process tree, so let Wine's job manager clean up on abrupt exit. */
static void penguin_manage_children(void)
{
    char enabled[2];
    BOOL already_managed = FALSE;
    JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits;
    HANDLE job;
    if (GetEnvironmentVariableA("PENGUIN_MANAGED_RUN", enabled, sizeof(enabled)) != 1 || enabled[0] != '1') return;
    if (IsProcessInJob(GetCurrentProcess(), NULL, &already_managed) && already_managed) return;
    job = CreateJobObjectW(NULL, NULL);
    if (!job) return;
    ZeroMemory(&limits, sizeof(limits));
    limits.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
    if (!SetInformationJobObject(job, JobObjectExtendedLimitInformation, &limits, sizeof(limits)) ||
        !AssignProcessToJobObject(job, GetCurrentProcess())) {
        CloseHandle(job);
        return;
    }
    managed_job = job; /* Non-inheritable handle; job membership covers children. */
}
static void penguin_console_restore(void)
{
    fflush(NULL);
    if (have_attributes) SetConsoleTextAttribute(console_output, original_attributes);
    if (original_input && GetConsoleCP() == PENGUIN_CONSOLE_CP) SetConsoleCP(original_input);
    if (original_output && GetConsoleOutputCP() == PENGUIN_CONSOLE_CP) SetConsoleOutputCP(original_output);
    if (managed_job) {
        /* A normal return preserves intentional background children. Forced
         * termination skips atexit and closes the armed job handle instead. */
        JOBOBJECT_EXTENDED_LIMIT_INFORMATION limits;
        ZeroMemory(&limits, sizeof(limits));
        SetInformationJobObject(managed_job, JobObjectExtendedLimitInformation, &limits, sizeof(limits));
        CloseHandle(managed_job);
    }
}
static void __attribute__((constructor(101))) penguin_console_startup(void)
{
#if PENGUIN_CONSOLE_CP == 437
    const char *locale = ".437";
#elif PENGUIN_CONSOLE_CP == 1252
    const char *locale = ".1252";
#else
    const char *locale = ".UTF-8";
#endif
    CONSOLE_SCREEN_BUFFER_INFO info;
    if (atexit(penguin_console_restore)) return;
    penguin_manage_children();
    original_input = GetConsoleCP(); original_output = GetConsoleOutputCP();
    console_output = GetStdHandle(STD_OUTPUT_HANDLE);
    have_attributes = GetConsoleScreenBufferInfo(console_output, &info);
    if (have_attributes) original_attributes = info.wAttributes;
    /* Keep numeric formatting and all other locale categories unchanged. */
    setlocale(LC_CTYPE, locale);
    /* Legacy MSVCRT has no UTF-8 locale; raw console I/O still needs its pages. */
    SetConsoleCP(PENGUIN_CONSOLE_CP);
    SetConsoleOutputCP(PENGUIN_CONSOLE_CP);
}

/* Wine's conhost --unix never signals the console input handle for terminal
 * keys, so cmd.exe's pause waits forever. The IDE links with
 * -Wl,--wrap=system and answers system("pause") here; any other command, or
 * input that is not a console, still goes to cmd.exe. Weak, so links without
 * the wrap (the setup self-test, which also builds this file as C++) still
 * resolve; there __wrap_system is never called. */
#ifdef __cplusplus
extern "C" {
#endif
int __real_system(const char *command) __attribute__((weak));
int __wrap_system(const char *command);
#ifdef __cplusplus
}
#endif

static int penguin_pause_command(const char *s, int *quiet)
{
    static const char word[] = "pause";
    size_t i;
    while (*s == ' ' || *s == '\t') s++;
    for (i = 0; word[i]; i++, s++)
        if ((*s | 0x20) != word[i]) return 0;
    while (*s == ' ' || *s == '\t') s++;
    *quiet = *s == '>';
    if (*quiet) {
        s++;
        while (*s == ' ' || *s == '\t') s++;
        if ((s[0] | 0x20) != 'n' || (s[1] | 0x20) != 'u' || (s[2] | 0x20) != 'l') return 0;
        s += 3;
        while (*s == ' ' || *s == '\t') s++;
    }
    return *s == '\0';
}

int __wrap_system(const char *command)
{
    HANDLE input = GetStdHandle(STD_INPUT_HANDLE);
    DWORD mode, count;
    INPUT_RECORD record;
    int quiet;
    if (!command || !penguin_pause_command(command, &quiet) || !GetConsoleMode(input, &mode))
        return __real_system(command);
    if (!quiet) fputs("Press any key to continue . . . ", stdout);
    fflush(NULL);
    FlushConsoleInputBuffer(input); /* like cmd, ignore keys typed earlier */
    for (;;) {
        if (!ReadConsoleInputW(input, &record, 1, &count)) return __real_system(command);
        if (record.EventType == KEY_EVENT && record.Event.KeyEvent.bKeyDown) {
            WORD key = record.Event.KeyEvent.wVirtualKeyCode;
            if (key != VK_SHIFT && key != VK_CONTROL && key != VK_MENU && key != VK_CAPITAL) break;
        }
    }
    if (!quiet) fputs("\n", stdout);
    fflush(stdout);
    return 0;
}
