// Penguin's own reader: Wine's ucrtbase aborts in _cscanf.
#include <conio.h>
#include <cstring>
#include "check.h"
int main() {
    matrix_wait_input("scan");
    int number=0;
    CHECK("conio.cscanf", cscanf("%d", &number) == 1 && number == 42);
    // Enter stays pending, as with the Microsoft CRT.
    CHECK("conio.cscanf_leaves_enter", _getch() == '\r');
    matrix_wait_input("many");
    int day=0, month=0; double price=0; char word[16]="", rest[16]="", letter=0; long long big=0;
    CHECK("conio.cscanf_types", cscanf("%d/%d %lf %15s %c %lld", &day, &month, &price, word, &letter, &big) == 6);
    CHECK("conio.cscanf_values", day==24 && month==12 && price==2.5 && !std::strcmp(word,"hola") && letter=='x' && big==9000000000LL);
    matrix_wait_input("next");
    CHECK("conio.cscanf_continues", cscanf("%d", &day) == 1 && day == 3);
    CHECK("conio.cscanf_set", _cscanf(" %*d %[a-c]", rest) == 1 && !std::strcmp(rest,"abc"));
    CHECK("conio.cscanf_width", cscanf("%2d%d", &day, &month) == 2 && day == 12 && month == 34);
    CHECK("conio.cscanf_backspace", cscanf("%d", &day) == 1 && day == 57);
    CHECK("conio.cscanf_mismatch", cscanf("%d", &day) == 0 && _getche() == 'z');
    return matrix_done();
}
