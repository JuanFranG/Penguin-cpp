// Typical course program: bits/stdc++.h, cin/cout, printf with accents, math, STL.
#include <bits/stdc++.h>
#include "check.h"
using namespace std;

int main()
{
    cout << "Español: áéíóú ñ ¿?" << endl;
    printf("PRINTF Español: ñandú\n");
    CHECK("stdlib.sqrt_pow", fabs(sqrt(2.0) * sqrt(2.0) - 2.0) < 1e-12 && pow(2, 10) == 1024);
    CHECK("stdlib.trig", fabs(sin(M_PI / 2) - 1.0) < 1e-12);
    vector<int> v = {5, 3, 9, 1};
    sort(v.begin(), v.end());
    CHECK("stdlib.sort", v == vector<int>({1, 3, 5, 9}));
    map<string, int> m{{"uno", 1}, {"dos", 2}};
    CHECK("stdlib.map", m["dos"] == 2);
    CHECK("stdlib.accumulate", accumulate(v.begin(), v.end(), 0) == 18);
    string s = to_string(3.5);
    CHECK("stdlib.to_string_stod", stod(s) == 3.5);
    char num[32];
    snprintf(num, sizeof num, "%.2f", 1234.5);
    CHECK("stdlib.printf_decimal_point", strcmp(num, "1234.50") == 0);
    CHECK("stdlib.long_long", LLONG_MAX == 9223372036854775807LL);
    unique_ptr<int> p = make_unique<int>(5);
    CHECK("stdlib.unique_ptr", *p == 5);

    matrix_wait_input("numbers");   // run.py sends "7 2.5 niño\r"
    int a; double b; string w;
    cin >> a >> b >> w;
    CHECK("stdlib.cin_int_double", a == 7 && b == 2.5);
    CHECK("stdlib.cin_utf8_word", w == "niño");
    cout << "LEIDO " << w << endl;
    return matrix_done();
}
