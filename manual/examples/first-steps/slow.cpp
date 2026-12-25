// Two ways to add the numbers from 1 to a limit. Profile it to see which one is slow.
#include <iostream>
using namespace std;

long long addOneByOne(int limit) {
    volatile long long total = 0; // volatile: the compiler must do every addition
    for (int number = 1; number <= limit; number++)
        total = total + number;
    return total;
}

long long addWithFormula(long long limit) {
    return limit * (limit + 1) / 2;
}

int main() {
    int limit = 100000000;
    long long sum = 0;

    for (int round = 0; round < 3; round++)
        sum = addOneByOne(limit);
    cout << "One by one:   " << sum << endl;
    cout << "With formula: " << addWithFormula(limit) << endl;
    return 0;
}
