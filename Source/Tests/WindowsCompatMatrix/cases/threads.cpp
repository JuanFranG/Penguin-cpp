// Threads and processes: Win32 threads and sync objects, std::thread, CreateProcess.
#include <windows.h>
#include <process.h>
#include <stdlib.h>
#include <string.h>
#include <atomic>
#include <mutex>
#include <thread>
#include <vector>
#include "check.h"

static volatile LONG counter = 0;
static CRITICAL_SECTION section;
static int guarded = 0;

static DWORD WINAPI worker(LPVOID)
{
    for (int i = 0; i < 10000; ++i) {
        InterlockedIncrement(&counter);
        EnterCriticalSection(&section); guarded++; LeaveCriticalSection(&section);
    }
    return 7;
}

static unsigned __stdcall crt_worker(void *arg) { *(int *)arg = 99; return 0; }

int main()
{
    InitializeCriticalSection(&section);
    HANDLE t[4];
    for (int i = 0; i < 4; ++i) t[i] = CreateThread(NULL, 0, worker, NULL, 0, NULL);
    CHECK("threads.WaitForMultipleObjects", WaitForMultipleObjects(4, t, TRUE, 10000) == WAIT_OBJECT_0);
    DWORD code = 0;
    GetExitCodeThread(t[0], &code);
    CHECK("threads.GetExitCodeThread", code == 7);
    for (HANDLE h : t) CloseHandle(h);
    CHECK("threads.InterlockedIncrement", counter == 40000);
    CHECK("threads.CriticalSection", guarded == 40000);
    DeleteCriticalSection(&section);

    HANDLE mutex = CreateMutexA(NULL, FALSE, NULL);
    CHECK("threads.CreateMutex_Wait", WaitForSingleObject(mutex, 1000) == WAIT_OBJECT_0 && ReleaseMutex(mutex));
    CloseHandle(mutex);

    int value = 0;
    HANDLE crt = (HANDLE)_beginthreadex(NULL, 0, crt_worker, &value, 0, NULL);
    WaitForSingleObject(crt, 5000); CloseHandle(crt);
    CHECK("threads._beginthreadex", value == 99);

    std::atomic<int> total{0};
    std::mutex m;
    int plain = 0;
    std::vector<std::thread> pool;
    for (int i = 0; i < 4; ++i)
        pool.emplace_back([&] { for (int k = 0; k < 10000; ++k) { total++; std::lock_guard<std::mutex> g(m); plain++; } });
    for (auto &th : pool) th.join();
    CHECK("threads.std_thread_atomic", total == 40000);
    CHECK("threads.std_mutex", plain == 40000);

    char cmd[] = "cmd /c exit 5";
    STARTUPINFOA si; PROCESS_INFORMATION pi;
    memset(&si, 0, sizeof si); si.cb = sizeof si;
    BOOL started = CreateProcessA(NULL, cmd, NULL, NULL, FALSE, 0, NULL, NULL, &si, &pi);
    DWORD exitCode = 0;
    if (started) { WaitForSingleObject(pi.hProcess, 10000); GetExitCodeProcess(pi.hProcess, &exitCode);
                   CloseHandle(pi.hProcess); CloseHandle(pi.hThread); }
    CHECK("threads.CreateProcessA_exit_code", started && exitCode == 5);

    CHECK("threads.SetEnvironmentVariableA", SetEnvironmentVariableA("PENGUIN_MATRIX", "si"));
    char env[16] = "";
    GetEnvironmentVariableA("PENGUIN_MATRIX", env, sizeof env);
    CHECK("threads.GetEnvironmentVariableA", strcmp(env, "si") == 0);
    // On Windows the CRT keeps its own copy: getenv does not see SetEnvironmentVariable.
    printf("INFO threads.getenv_after_SetEnvironmentVariable visible=%d (Windows: 0)\n", getenv("PENGUIN_MATRIX") != NULL);
    CHECK("threads._putenv_getenv", _putenv("PENGUIN_MATRIX2=si") == 0 && getenv("PENGUIN_MATRIX2") && strcmp(getenv("PENGUIN_MATRIX2"), "si") == 0);
    CHECK("threads.GetCurrentProcessId", GetCurrentProcessId() > 0 && _getpid() > 0);
    return matrix_done();
}
