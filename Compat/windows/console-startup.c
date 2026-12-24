/* SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Penguin cpp contributors. See Compat/windows/LICENSE.
 * Keep the C runtime and the Windows console on the same initial code page.
 * This runs once before main; explicit settings made by the program take over.
 */
#ifdef PENGUIN_DEBUG /* builds with debug information */
#include "debug-server.c"
#endif
#include <windows.h>
#include <locale.h>
#include <stdio.h>
#include <stdlib.h>
#ifndef PENGUIN_CONSOLE_CP
#define PENGUIN_CONSOLE_CP 65001
#endif
#if PENGUIN_CONSOLE_CP /* 0: the program manages its own console, or has none */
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
/* Wine's conhost --unix does not process terminal keys while a program only
 * waits on the console input handle, as cmd.exe's pause does: it never wakes
 * up (Compat/upstream/WINE-BUGS.md). An input request gets it going, so ask
 * for something harmless now and then. That covers pause
 * wherever it is written: system("cls & pause"), if, for, .bat files or a
 * child started with CreateProcess. */
static DWORD WINAPI penguin_console_wake(LPVOID main_thread)
{
    HANDLE input = GetStdHandle(STD_INPUT_HANDLE);
    DWORD count;
    /* Ends with the main thread, so that pthread_exit() in main still works. */
    while (WaitForSingleObject((HANDLE)main_thread, 30) == WAIT_TIMEOUT &&
           GetNumberOfConsoleInputEvents(input, &count)) {}
    CloseHandle((HANDLE)main_thread);
    return 0;
}
static void penguin_console_keep_awake(void)
{
    HANDLE main_thread, thread;
    DWORD mode;
    if (!GetConsoleMode(GetStdHandle(STD_INPUT_HANDLE), &mode) ||
        !DuplicateHandle(GetCurrentProcess(), GetCurrentThread(), GetCurrentProcess(), &main_thread, SYNCHRONIZE, FALSE, 0)) return;
    thread = CreateThread(NULL, 65536, penguin_console_wake, main_thread, 0, NULL);
    if (thread) CloseHandle(thread); else CloseHandle(main_thread);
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
    penguin_console_keep_awake();
}
#endif
