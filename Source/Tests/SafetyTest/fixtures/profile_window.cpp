// The user closes the window of a program that is being profiled
#include <graphics.h>
#ifndef _WIN32
extern "C" bool SDL_PushEvent(void *);
#endif

void dibuja(int number) { circle(100 + number * 10, 100, 40); floodfill(100 + number * 10, 100, WHITE); }

int main()
{
    initwindow(300, 200, "Perfil");
    for (int i = 0; i < 5; i++) dibuja(i);
#ifdef _WIN32
    PostMessageA(FindWindowA("PenguinBGI", nullptr), WM_CLOSE, 0, 0);
#else
    alignas(8) unsigned event[32] = {0x100}; // SDL_EVENT_QUIT, as the menu, the Dock and the last window
    SDL_PushEvent(event);
#endif
    for (;;) delay(20);
}
