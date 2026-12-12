// Timing and dates: Win32 counters, SYSTEMTIME and the C/C++ clocks.
#include <windows.h>
#include <time.h>
#include <chrono>
#include <thread>
#include "check.h"

int main()
{
    DWORD a = GetTickCount();
    ULONGLONG a64 = GetTickCount64();
    LARGE_INTEGER freq, c0, c1;
    CHECK("time.QueryPerformanceFrequency", QueryPerformanceFrequency(&freq) && freq.QuadPart > 0);
    QueryPerformanceCounter(&c0);
    Sleep(100);
    QueryPerformanceCounter(&c1);
    double ms = (c1.QuadPart - c0.QuadPart) * 1000.0 / freq.QuadPart;
    CHECK("time.QueryPerformanceCounter_100ms", ms >= 80 && ms < 2000);
    CHECK("time.GetTickCount_advances", GetTickCount() - a >= 80);
    CHECK("time.GetTickCount64_advances", GetTickCount64() - a64 >= 80);

    SYSTEMTIME local, utc;
    GetLocalTime(&local);
    GetSystemTime(&utc);
    CHECK("time.GetLocalTime", local.wYear >= 2024 && local.wMonth >= 1 && local.wMonth <= 12);
    CHECK("time.GetSystemTime", utc.wYear >= 2024);

    time_t now = time(NULL);
    struct tm *tmv = localtime(&now);
    CHECK("time.time_localtime", tmv && tmv->tm_year + 1900 >= 2024);
    char buf[64];
    CHECK("time.strftime", strftime(buf, sizeof buf, "%Y-%m-%d", tmv) == 10);

    clock_t k0 = clock();
    volatile double sink = 0;
    for (int i = 0; i < 20000000; ++i) sink += i * 0.5;
    CHECK("time.clock_advances", clock() > k0);

    auto s0 = std::chrono::steady_clock::now();
    std::this_thread::sleep_for(std::chrono::milliseconds(100));
    auto d = std::chrono::duration_cast<std::chrono::milliseconds>(std::chrono::steady_clock::now() - s0).count();
    CHECK("time.chrono_sleep_for", d >= 80 && d < 2000);
    srand((unsigned)time(NULL));
    int r = rand();
    CHECK("time.srand_rand", r >= 0 && r <= RAND_MAX);
    return matrix_done();
}
