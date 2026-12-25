// Keys as on Windows, sharing the terminal with cin and with kbhit loops.
#include <conio.h>
#include <iostream>
#include <string>
#include <unistd.h>
#include "check.h"
using namespace std;

static bool wait_key() { for (int i = 0; i < 300; i++) { if (kbhit()) return true; usleep(10000); } return false; }
static bool keys(int first, int second) { int a = getch(), b = getch(); return a == first && b == second; }

int main()
{
    CHECK("keyboard.idle", !kbhit() && !_kbhit());
    matrix_wait_input("letter");
    CHECK("keyboard.kbhit", wait_key() && kbhit());
    CHECK("keyboard.letter", _getch() == 'a' && !kbhit());
    matrix_wait_input("special");
    CHECK("keyboard.arrows", keys(224, 72) && keys(224, 80) && keys(224, 77) && keys(224, 75));
    CHECK("keyboard.application_arrow", keys(224, 72));
    CHECK("keyboard.control_arrow", keys(224, 77));
    CHECK("keyboard.function_keys", keys(0, 59) && keys(0, 63) && keys(224, 133));
    CHECK("keyboard.editing_keys", keys(224, 83) && keys(224, 73) && keys(224, 71));
    CHECK("keyboard.enter_and_backspace", getch() == '\r' && getch() == '\b');
    matrix_wait_input("escape");
    CHECK("keyboard.escape_alone", getch() == 27);
    matrix_wait_input("number");
    int number = 0;
    cin >> number;
    CHECK("keyboard.cin", number == 42);
    matrix_wait_input("after_cin");
    CHECK("keyboard.getch_after_cin", getch() == 'k');
    matrix_wait_input("line");
    string line;
    getline(cin >> ws, line);
    CHECK("keyboard.getline", line == "hola mundo");
    kbhit(); // as a game that ends: cin works again a moment later
    usleep(700000);
    matrix_wait_input("after_kbhit");
    getline(cin, line);
    CHECK("keyboard.cin_after_kbhit", line == "otra");
    CHECK("keyboard.ungetch", ungetch('u') == 'u' && kbhit() && getch() == 'u');
    matrix_wait_input("echo");
    CHECK("keyboard.getche", getche() == 'e');
    char buffer[8] = {6};
    matrix_wait_input("cgets");
    CHECK("keyboard.cgets", string(cgets(buffer)) == "abXYZ" && buffer[1] == 5);
    return matrix_done();
}
