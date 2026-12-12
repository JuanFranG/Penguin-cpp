// Console calls common in class exercises: colours, cursor, clear screen, title, system().
#include <windows.h>
#include <stdlib.h>
#include <string.h>
#include "check.h"

int main()
{
    HANDLE out = GetStdHandle(STD_OUTPUT_HANDLE);
    CHECK("console.GetStdHandle", out != INVALID_HANDLE_VALUE && out != NULL);

    CONSOLE_SCREEN_BUFFER_INFO info;
    BOOL haveInfo = GetConsoleScreenBufferInfo(out, &info);
    CHECK("console.GetConsoleScreenBufferInfo", haveInfo && info.dwSize.X > 0 && info.dwSize.Y > 0);

    CHECK("console.SetConsoleTextAttribute", SetConsoleTextAttribute(out, FOREGROUND_GREEN | FOREGROUND_INTENSITY));
    printf("COLOR_TEXT verde\n");
    SetConsoleTextAttribute(out, FOREGROUND_RED | FOREGROUND_GREEN | FOREGROUND_BLUE);

    // Read back before printing anything: each CHECK line moves the cursor.
    COORD pos = {10, 3};
    BOOL moved = SetConsoleCursorPosition(out, pos);
    CONSOLE_SCREEN_BUFFER_INFO after;
    GetConsoleScreenBufferInfo(out, &after);
    CHECK("console.SetConsoleCursorPosition", moved);
    printf("INFO console.cursor_after_move %d,%d\n", after.dwCursorPosition.X, after.dwCursorPosition.Y);
    CHECK("console.cursor_position_read_back", after.dwCursorPosition.X == 10 && after.dwCursorPosition.Y == 3);
    printf("\n");

    CONSOLE_CURSOR_INFO cursor = {25, FALSE};
    CHECK("console.SetConsoleCursorInfo", SetConsoleCursorInfo(out, &cursor));
    cursor.bVisible = TRUE; SetConsoleCursorInfo(out, &cursor);

    CHECK("console.SetConsoleTitleA", SetConsoleTitleA("Penguin matrix"));
    char title[64] = "";
    GetConsoleTitleA(title, sizeof title);
    CHECK("console.GetConsoleTitleA", strcmp(title, "Penguin matrix") == 0);

    // The usual hand-written clear screen.
    DWORD written = 0;
    COORD home = {0, 0};
    BOOL filled = FillConsoleOutputCharacterA(out, ' ', info.dwSize.X * info.dwSize.Y, home, &written);
    CHECK("console.FillConsoleOutputCharacterA", filled && written > 0);
    FillConsoleOutputAttribute(out, info.wAttributes, info.dwSize.X * info.dwSize.Y, home, &written);
    SetConsoleCursorPosition(out, home);

    CHECK("console.system_cls", system("cls") == 0);
    CHECK("console.system_color", system("color 0A") == 0);
    system("color 07");
    CHECK("console.system_echo", system("echo SYSTEM_ECHO_OK") == 0);

    DWORD t0 = GetTickCount();
    Sleep(200);
    DWORD slept = GetTickCount() - t0;
    CHECK("console.Sleep_200ms", slept >= 150 && slept < 2000);

    // Beep needs an audio device; its result is recorded, not required.
    printf("INFO console.Beep returned %d\n", (int)Beep(750, 50));

    matrix_wait_input("pause");
    CHECK("console.system_pause", system("pause") == 0);
    return matrix_done();
}
