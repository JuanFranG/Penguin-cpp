// Windows ignores letter case in header names, so class code often capitalizes them.
#include <Winsock2.h>
#include <Windows.h>
#include <MMSystem.h>
#include <Conio.h>
#include "check.h"

int main()
{
    CHECK("header_case.windows", GetCurrentProcessId() != 0);
    CHECK("header_case.winsock2", htons(1) == 256);
    CHECK("header_case.mmsystem", timeGetTime() != 0);
    CHECK("header_case.conio", _kbhit() == 0);
    return matrix_done();
}
