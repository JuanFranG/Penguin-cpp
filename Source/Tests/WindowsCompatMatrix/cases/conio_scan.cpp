// Kept separate: shipped Wine engines abort at this unimplemented CRT entry.
#include <conio.h>
#include "check.h"
int main() {
    matrix_wait_input("scan");
    int number=0;
    CHECK("conio.cscanf", cscanf("%d", &number) == 1 && number == 42);
    return matrix_done();
}
