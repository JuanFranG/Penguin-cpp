/* Only for the tests: the few Windows calls of the graphics cases, on SDL, so
 * that the same cases check graphics.h in Windows and here. Never installed. */
#ifndef PENGUIN_TEST_WINDOWS_H
#define PENGUIN_TEST_WINDOWS_H
#include <SDL3/SDL.h>
#include <graphics.h>
#include <pthread.h>
#include <string.h>

typedef SDL_Window *HWND, *HDC;
typedef unsigned COLORREF, DWORD;
typedef void *LPVOID;
#define WINAPI
#define RGB(r, g, b) ((unsigned)(r) | (unsigned)(g) << 8 | (unsigned)(b) << 16)
#define MAKELPARAM(x, y) ((long)(x) | (long)(y) << 16)
enum { WM_CLOSE = 0x10, WM_KEYDOWN = 0x100, WM_CHAR = 0x102, WM_COMMAND = 0x111, VK_UP = 0x26, IDOK = 1, SWP_NOMOVE = 2, SWP_NOZORDER = 4 };
enum { INFINITE = -1 };
typedef struct { long long QuadPart; } LARGE_INTEGER;
static inline void QueryPerformanceFrequency(LARGE_INTEGER *f) { f->QuadPart = 1000000000; }
static inline void QueryPerformanceCounter(LARGE_INTEGER *c) { c->QuadPart = (long long)SDL_GetTicksNS(); }
static inline void Sleep(int ms) { SDL_Delay((Uint32)ms); }

/* Simulated windows have no title bar and close a message box by themselves; a
 * real one waits for a person, so it is not opened. */
static const bool penguin_test_simulated = !SDL_getenv("PENGUIN_NATIVE_WINDOWS");
static inline int penguin_test_height() { return getwindowheight() + penguin_test_simulated; }
static inline void penguin_test_box(const char *text) { if (penguin_test_simulated) showerrorbox(text); }
#define getwindowheight penguin_test_height
#define showerrorbox penguin_test_box

static inline bool IsWindow(HWND window)
{
    int count = 0;
    bool found = false;
    SDL_Window **all = SDL_GetWindows(&count);
    for (int i = 0; i < count; i++) found = found || all[i] == window;
    SDL_free(all);
    return found;
}
static inline HWND FindWindowA(const char *type, const char *title)
{
    int count = 0;
    HWND found = NULL;
    if (!type) return (HWND)1; /* the message box: SDL's test drivers answer it themselves */
    SDL_Window **all = SDL_GetWindows(&count);
    for (int i = 0; i < count; i++) if (!title || !strcmp(SDL_GetWindowTitle(all[i]), title)) found = all[i];
    SDL_free(all);
    return found;
}
static inline bool IsWindowVisible(HWND window) { return !(SDL_GetWindowFlags(window) & SDL_WINDOW_HIDDEN); }

/* What the window shows: its texture, drawn again, and read from the renderer */
struct penguin_test_pixel { HWND window; int x, y; COLORREF color; };
static inline void SDLCALL penguin_test_read(void *argument)
{
    penguin_test_pixel *p = (penguin_test_pixel *)argument;
    penguin_bgi_state *state = (penguin_bgi_state *)SDL_GetPointerProperty(SDL_GetWindowProperties(p->window), "penguin", NULL);
    SDL_Renderer *renderer = SDL_GetRenderer(p->window);
    SDL_FRect whole = {0, 0, (float)state->width, (float)state->height};
    float scale = 1;
    Uint8 r = 0, g = 0, b = 0, a;
    SDL_GetRenderScale(renderer, &scale, NULL);
    SDL_RenderClear(renderer);
    SDL_RenderTexture(renderer, (SDL_Texture *)state->system.texture, NULL, &whole);
    SDL_Surface *surface = SDL_RenderReadPixels(renderer, NULL);
    if (surface) SDL_ReadSurfacePixel(surface, (int)((p->x + .5f) * scale), (int)((p->y + .5f) * scale), &r, &g, &b, &a);
    SDL_DestroySurface(surface);
    SDL_RenderPresent(renderer);
    p->color = RGB(r, g, b);
}
static inline HDC GetDC(HWND window) { return window; }
static inline void ReleaseDC(HWND, HDC) {}
static inline COLORREF GetPixel(HDC dc, int x, int y)
{
    penguin_test_pixel pixel = {dc, x, y, 0xFFFFFFFF};
    SDL_RunOnMainThread(penguin_test_read, &pixel, true);
    return pixel.color;
}

static inline void PostMessageA(HWND window, unsigned message, long w, long l)
{
    static char texts[64][2];
    static int used;
    SDL_Event event;
    if (message == WM_COMMAND) return;
    SDL_zero(event);
    event.window.windowID = SDL_GetWindowID(window);
    switch (message) {
    case WM_CHAR:
        event.type = SDL_EVENT_TEXT_INPUT;
        texts[used][0] = (char)w;
        event.text.text = texts[used++ % 64];
        break;
    case WM_KEYDOWN: event.type = SDL_EVENT_KEY_DOWN; event.key.key = w == VK_UP ? SDLK_UP : (SDL_Keycode)w; break;
    case WM_CLOSE: event.type = SDL_EVENT_WINDOW_CLOSE_REQUESTED; break;
    default:
        event.type = SDL_EVENT_MOUSE_BUTTON_DOWN;
        event.button.button = message == WM_RBUTTONDOWN ? SDL_BUTTON_RIGHT : SDL_BUTTON_LEFT;
        event.button.x = (float)(l & 0xFFFF); event.button.y = (float)(l >> 16);
    }
    SDL_PushEvent(&event);
}
static inline void SetWindowPos(HWND window, void *, int, int, int width, int height, int)
{
    struct size { HWND window; int width, height; } wanted = {window, width, height};
    SDL_RunOnMainThread([](void *p) { size *s = (size *)p; SDL_SetWindowSize(s->window, s->width, s->height); }, &wanted, true);
}

struct penguin_test_thread { pthread_t id; DWORD (*run)(LPVOID); void *argument; DWORD result; };
typedef penguin_test_thread *HANDLE;
static inline HANDLE CreateThread(void *, int, DWORD (*run)(LPVOID), void *argument, int, void *)
{
    HANDLE thread = new penguin_test_thread{pthread_t(), run, argument, 0};
    pthread_create(&thread->id, NULL, [](void *p) -> void * { HANDLE t = (HANDLE)p; t->result = t->run(t->argument); return NULL; }, thread);
    return thread;
}
static inline void WaitForSingleObject(HANDLE thread, int) { pthread_join(thread->id, NULL); }
static inline void GetExitCodeThread(HANDLE thread, DWORD *code) { *code = thread->result; }
#endif
