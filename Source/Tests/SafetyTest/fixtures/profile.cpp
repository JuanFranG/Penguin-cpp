// What the profile must tell apart. lenta is the slow one, whoever calls it
#include <algorithm>
#include <chrono>
#include <stdexcept>
#include <thread>
#include <vector>
using namespace std;

void lenta(double seconds)
{
    // Work, not time: another program may have the processor
    volatile double sum = 0;
    for (long i = 0; i < (long)(seconds * 300000000); i++) sum = sum + i;
}
int rapida(int number) { return number + 1; }
int recursiva(int depth) { if (depth == 0) { lenta(0.1); return 0; } return 1 + recursiva(depth - 1); }
void lanza(int depth) { if (depth == 0) throw runtime_error("fin"); lanza(depth - 1); }
void atrapa() { for (int i = 0; i < 100; i++) try { lanza(3); } catch (const exception &) { rapida(i); } }
bool menor(int first, int second) { return first < second; }
void ordena()
{
    vector<int> numbers;
    for (int i = 0; i < 20000; i++) numbers.push_back(i * 7919 % 20011);
    sort(numbers.begin(), numbers.end(), menor);
}
void duerme() { this_thread::sleep_for(chrono::milliseconds(600)); }

int main()
{
    for (int i = 0; i < 7; i++) rapida(i);
    recursiva(20);
    atrapa();
    ordena();
    thread first(lenta, 0.4), second(lenta, 0.4);
    first.join();
    second.join();
    duerme();
}
