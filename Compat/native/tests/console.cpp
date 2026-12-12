// SPDX-License-Identifier: MIT
#include <bits/stdc++.h>
#include <conio.h>
int main() {
    std::vector<int> values{3, 1, 2};
    std::sort(values.begin(), values.end());
    if (values[0] != 1) {
        return 1;
    }
    clrscr(); gotoxy(3, 2); textcolor(RED); textbackground(BLUE);
    std::cout << "READY " << kbhit() << std::endl;
    while (!kbhit()) {
        std::this_thread::sleep_for(std::chrono::milliseconds(1));
    }
    int key = _getch();
    std::cout << "KEY " << key << std::endl;
    if (key != 'Q' || _kbhit()) return 1;
    std::cout << "ECHO_READY" << std::endl;
    int echo = getche();
    std::cout << "ECHO " << echo << std::endl;
    std::cout << "GETCH_READY" << std::endl;
    int plain = getch();
    std::cout << "PLAIN " << plain << std::endl;
    textcolor(LIGHTGRAY); textbackground(BLACK);
    return echo == 'Z' && plain == 'R' ? 0 : 1;
}
