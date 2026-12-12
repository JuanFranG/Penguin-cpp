// The original length-prefixed console input contract, through MinGW/UCRT.
#include <conio.h>
#include <cstring>
#include "check.h"
int main() {
    matrix_wait_input("cgets");
    char buffer[34] = {31};
    char *result = cgets(buffer);
    CHECK("conio.cgets", result == buffer+2 && buffer[1] == 5 && !std::strcmp(buffer+2,"hello"));
    return matrix_done();
}
