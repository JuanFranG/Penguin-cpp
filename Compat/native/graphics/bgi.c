/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. What graphics.h needs from macOS and Linux: a window
 * with SDL3, text with FreeType, image files with stb_image.
 *
 * One thread owns every window. On Linux it starts with the first window. macOS
 * only allows the first thread, so there penguin_entry runs main in another one
 * and keeps the first for the windows; until one is opened it only waits. */
#include <errno.h>
#include <graphics.h>
#undef getch
#undef kbhit
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>
#include <SDL3/SDL.h>
#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_OUTLINE_H
#include FT_TRUETYPE_TABLES_H
#ifdef __APPLE__
#include <CoreText/CoreText.h>
#include <objc/message.h>
/* The linker takes these with the library: programs need no -framework */
#define FRAMEWORK(name) __asm__(".linker_option \"-framework\", \"" name "\"")
FRAMEWORK("Carbon");
FRAMEWORK("Cocoa");
FRAMEWORK("CoreText");
FRAMEWORK("CoreVideo");
FRAMEWORK("IOKit");
FRAMEWORK("Metal");
FRAMEWORK("QuartzCore");
FRAMEWORK("UniformTypeIdentifiers");
#endif
#define STBI_NO_PSD
#define STBI_NO_TGA
#define STBI_NO_HDR
#define STBI_NO_PIC
#define STBI_NO_PNM
#define STBI_NO_LINEAR
#define STB_IMAGE_STATIC
#define STB_IMAGE_IMPLEMENTATION
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wsign-compare"
static const char *stbi__g_failure_reason; /* SDL's copy leaves it out, but its GIF reader sets it */
#include "stb_image.h" /* the one SDL carries */
#pragma GCC diagnostic pop

penguin_bgi_all penguin_bgi_program;

/* ---- The window thread ---- */

static pthread_mutex_t start_lock = PTHREAD_MUTEX_INITIALIZER;
static SDL_Semaphore *start_done;
static pthread_t window_thread;
static volatile int running, stopped, open_windows;
static Uint32 call_event;

typedef struct { void (*run)(void *); void *argument; SDL_Semaphore *done; } request;

static penguin_bgi_state *state_of(SDL_WindowID id)
{
    SDL_Window *window = SDL_GetWindowFromID(id);
    return window ? (penguin_bgi_state *)SDL_GetPointerProperty(SDL_GetWindowProperties(window), "penguin", NULL) : NULL;
}

/* A part of the visible page to the texture, and the texture to the window. */
static void present(penguin_bgi_state *state, const SDL_Rect *part)
{
    SDL_Renderer *renderer = (SDL_Renderer *)state->system.renderer;
    SDL_Texture *texture = (SDL_Texture *)state->system.texture;
    SDL_FRect whole = {0, 0, (float)state->width, (float)state->height};
    void *pixels;
    int pitch, x, y, width, height, wide, high;
    if (part && SDL_LockTexture(texture, part, &pixels, &pitch)) {
        const unsigned *page = state->pages[state->visible];
        for (y = 0; y < part->h; y++) {
            const unsigned *in = page + (size_t)(part->y + y) * state->stride + part->x;
            Uint32 *out = (Uint32 *)((Uint8 *)pixels + (size_t)y * pitch);
            for (x = 0; x < part->w; x++) out[x] = penguin_bgi_shown(state, in[x]);
        }
        SDL_UnlockTexture(texture);
    }
    /* The canvas measures points; a dense screen has more pixels. */
    if (SDL_GetWindowSize((SDL_Window *)state->system.window, &width, &height) &&
        SDL_GetWindowSizeInPixels((SDL_Window *)state->system.window, &wide, &high) && width > 0 && height > 0)
        SDL_SetRenderScale(renderer, (float)wide / (float)width, (float)high / (float)height);
    SDL_RenderClear(renderer);
    SDL_RenderTexture(renderer, texture, NULL, &whole);
    SDL_RenderPresent(renderer);
}
static void present_all(penguin_bgi_state *state)
{
    SDL_Rect whole = {0, 0, state->width, state->height};
    present(state, &whole);
}

/* The next character of UTF-8, or -1 */
static int next_character(const unsigned char **text)
{
    static const int least[4] = {0, 0x80, 0x800, 0x10000};
    const unsigned char *t = *text;
    int more = *t < 0x80 ? 0 : (*t & 0xE0) == 0xC0 ? 1 : (*t & 0xF0) == 0xE0 ? 2 : (*t & 0xF8) == 0xF0 ? 3 : -1, code, i;
    if (more < 0) return -1;
    code = more ? *t & (0x3F >> more) : *t;
    for (i = 1; i <= more; i++) {
        if ((t[i] & 0xC0) != 0x80) return -1;
        code = code << 6 | (t[i] & 0x3F);
    }
    if (code < least[more] || code > 0x10FFFF || (code >= 0xD800 && code < 0xE000)) return -1;
    *text = t + more + 1;
    return code;
}

static void key_down(penguin_bgi_state *state, const SDL_KeyboardEvent *key)
{
    int code = 0;
    switch (key->key) { /* like DOS: a 0, then the scan code */
    case SDLK_HOME: code = 71; break;
    case SDLK_UP: code = 72; break;
    case SDLK_PAGEUP: code = 73; break;
    case SDLK_LEFT: code = 75; break;
    case SDLK_RIGHT: code = 77; break;
    case SDLK_END: code = 79; break;
    case SDLK_DOWN: code = 80; break;
    case SDLK_PAGEDOWN: code = 81; break;
    case SDLK_INSERT: code = 82; break;
    case SDLK_DELETE: code = 83; break;
    case SDLK_RETURN: case SDLK_KP_ENTER: penguin_bgi_push(state, 13); return;
    case SDLK_ESCAPE: penguin_bgi_push(state, 27); return;
    case SDLK_BACKSPACE: penguin_bgi_push(state, 8); return;
    case SDLK_TAB: penguin_bgi_push(state, 9); return;
    default:
        if (key->key >= SDLK_F1 && key->key <= SDLK_F10) code = 59 + (int)(key->key - SDLK_F1);
        else if (key->key >= 'a' && key->key <= 'z' && (key->mod & SDL_KMOD_CTRL) && !(key->mod & (SDL_KMOD_ALT | SDL_KMOD_GUI)))
            penguin_bgi_push(state, (int)key->key - 'a' + 1);
    }
    if (!code) return;
    penguin_bgi_push(state, 0);
    penguin_bgi_push(state, code);
}

#ifndef __APPLE__
extern void _mcleanup(void) __attribute__((weak));
#endif
/* The user closed the window: not exit(), the program may be anywhere. */
static void leave(void)
{
    if (!ftrylockfile(stdout)) { fflush(stdout); funlockfile(stdout); }
    penguin_console_release();
    if (penguin_bgi_program.save_profile) penguin_bgi_program.save_profile();
#ifndef __APPLE__
    if (_mcleanup) _mcleanup(); /* the same for gprof */
#endif
    _exit(0);
}

static void handle(const SDL_Event *event)
{
    static const unsigned down[6] = {0, WM_LBUTTONDOWN, WM_MBUTTONDOWN, WM_RBUTTONDOWN, WM_XBUTTONDOWN, WM_XBUTTONDOWN};
    penguin_bgi_state *state;
    if (event->type == call_event) {
        request *asked = (request *)event->user.data1;
        asked->run(asked->argument);
        SDL_SignalSemaphore(asked->done);
        return;
    }
    if (event->type == SDL_EVENT_QUIT) leave(); /* from the menu or the Dock */
    state = state_of(event->window.windowID); /* the same place in every event used here */
    if (!state) return;
    switch (event->type) {
    case SDL_EVENT_WINDOW_CLOSE_REQUESTED:
        if (state->exit_on_close) leave();
        break;
    case SDL_EVENT_WINDOW_EXPOSED:
        if (state->manual) present(state, NULL); else present_all(state);
        break;
    case SDL_EVENT_WINDOW_RESIZED:
        if (event->window.data1 != state->width || event->window.data2 != state->height) penguin_bgi_set(&state->resized, 1);
        present(state, NULL);
        break;
    case SDL_EVENT_KEY_DOWN:
        key_down(state, &event->key);
        break;
    case SDL_EVENT_TEXT_INPUT: {
        const unsigned char *text = (const unsigned char *)event->text.text;
        int code;
        while (*text && (code = next_character(&text)) >= 0) if (code < 256) penguin_bgi_push(state, code);
        break;
    }
    case SDL_EVENT_MOUSE_MOTION:
        penguin_bgi_mouse(state, WM_MOUSEMOVE, (int)event->motion.x, (int)event->motion.y);
        break;
    case SDL_EVENT_MOUSE_BUTTON_DOWN: case SDL_EVENT_MOUSE_BUTTON_UP:
        if (event->button.button >= 1 && event->button.button <= 5)
            penguin_bgi_mouse(state, down[event->button.button] + (event->type == SDL_EVENT_MOUSE_BUTTON_UP), (int)event->button.x, (int)event->button.y);
        break;
    case SDL_EVENT_MOUSE_WHEEL:
        penguin_bgi_mouse(state, event->wheel.y != 0 ? WM_MOUSEWHEEL : WM_MOUSEHWHEEL, state->mouse_x, state->mouse_y);
        break;
    }
}

static void window_loop(void)
{
    SDL_Event event;
    int i;
    window_thread = pthread_self();
    SDL_SetHint(SDL_HINT_NO_SIGNAL_HANDLERS, "1"); /* Control-C ends the program, as always */
    SDL_SetHint(SDL_HINT_QUIT_ON_LAST_WINDOW_CLOSE, "0");
    SDL_SetHint(SDL_HINT_VIDEO_ALLOW_SCREENSAVER, "1");
    running = SDL_Init(SDL_INIT_VIDEO);
    if (running) call_event = SDL_RegisterEvents(1);
    SDL_SignalSemaphore(start_done);
    while (running && !stopped) {
        if (SDL_WaitEventTimeout(&event, open_windows ? 15 : -1))
            do handle(&event); while (!stopped && SDL_PollEvent(&event));
        for (i = 0; i < PENGUIN_BGI_WINDOWS; i++) {
            penguin_bgi_state *state = &penguin_bgi_program.windows[i];
            if (state->system.texture && !state->manual && penguin_bgi_set(&state->dirty, 0)) present_all(state);
        }
    }
}

/* Runs something in the window thread and waits for it. */
static void call(void (*run)(void *), void *argument)
{
    request asked = {run, argument, NULL};
    SDL_Event event;
    if (pthread_equal(pthread_self(), window_thread)) { run(argument); return; } /* a mouse handler */
    asked.done = SDL_CreateSemaphore(0);
    SDL_zero(event);
    event.type = call_event;
    event.user.data1 = &asked;
    if (asked.done && SDL_PushEvent(&event)) SDL_WaitSemaphore(asked.done);
    SDL_DestroySemaphore(asked.done);
}

static void close_window(void *argument)
{
    penguin_bgi_state *state = (penguin_bgi_state *)argument;
    if (!state->system.window) return;
    if (state->system.texture) SDL_DestroyTexture((SDL_Texture *)state->system.texture);
    if (state->system.renderer) SDL_DestroyRenderer((SDL_Renderer *)state->system.renderer);
    SDL_DestroyWindow((SDL_Window *)state->system.window);
    state->system.texture = state->system.renderer = state->system.window = NULL;
    open_windows--;
}
static void stop(void *unused)
{
    int i;
    (void)unused;
    for (i = 0; i < PENGUIN_BGI_WINDOWS; i++) close_window(&penguin_bgi_program.windows[i]);
    stopped = 1;
}
/* Before the program's memory goes away */
static void at_exit(void) { if (running && !stopped) call(stop, NULL); }

#ifdef __APPLE__
static int program_argc;
static char **program_argv, **program_env;
extern int main(int, char **, char **);
static SDL_Semaphore *start_wanted;
static int entered;

static void *run_program(void *unused)
{
    (void)unused;
    exit(main(program_argc, program_argv, program_env));
}
int penguin_entry(int argc, char **argv, char **env)
{
    pthread_attr_t attributes;
    pthread_t program;
    struct rlimit stack;
    program_argc = argc; program_argv = argv; program_env = env;
    start_wanted = SDL_CreateSemaphore(0); start_done = SDL_CreateSemaphore(0);
    window_thread = pthread_self();
    pthread_attr_init(&attributes);
    /* The same room for recursion that the first thread has */
    if (!getrlimit(RLIMIT_STACK, &stack) && stack.rlim_cur != RLIM_INFINITY && stack.rlim_cur >= 1 << 20)
        pthread_attr_setstacksize(&attributes, stack.rlim_cur & ~(rlim_t)0x3FFF);
    entered = start_wanted && start_done;
    if (!entered || pthread_create(&program, &attributes, run_program, NULL)) return main(argc, argv, env);
    while (!stopped) { SDL_WaitSemaphore(start_wanted); window_loop(); }
    for (;;) pause(); /* the program is ending */
}
static int start_thread(void)
{
    if (!entered) {
        fputs("graphics.h: link the program with -Wl,-e,_penguin_entry\n", stderr);
        return 0;
    }
    SDL_SignalSemaphore(start_wanted);
    return 1;
}
#else
static void *run_windows(void *unused)
{
    (void)unused;
    window_loop();
    return NULL;
}
static int start_thread(void)
{
    pthread_t thread;
    if (!start_done) start_done = SDL_CreateSemaphore(0);
    return start_done && !pthread_create(&thread, NULL, run_windows, NULL) && !pthread_detach(thread);
}
#endif

static int start(void)
{
    static int registered;
    pthread_mutex_lock(&start_lock);
    if (!running && !stopped && start_thread()) {
        SDL_WaitSemaphore(start_done);
        if (running && !registered) registered = !atexit(at_exit);
    }
    pthread_mutex_unlock(&start_lock);
    return running && !stopped;
}

/* ---- What bgi.h asks for ---- */

static void open_window(void *argument)
{
    penguin_bgi_state *state = (penguin_bgi_state *)argument;
    SDL_PropertiesID properties = SDL_CreateProperties();
    SDL_Window *window;
    SDL_Renderer *renderer;
    int centered = !state->left && !state->top; /* the corner is under the menu bar or the panel */
    SDL_SetStringProperty(properties, SDL_PROP_WINDOW_CREATE_TITLE_STRING, state->title);
    SDL_SetNumberProperty(properties, SDL_PROP_WINDOW_CREATE_X_NUMBER, centered ? (Sint64)SDL_WINDOWPOS_CENTERED : state->left);
    SDL_SetNumberProperty(properties, SDL_PROP_WINDOW_CREATE_Y_NUMBER, centered ? (Sint64)SDL_WINDOWPOS_CENTERED : state->top);
    SDL_SetNumberProperty(properties, SDL_PROP_WINDOW_CREATE_WIDTH_NUMBER, state->width);
    SDL_SetNumberProperty(properties, SDL_PROP_WINDOW_CREATE_HEIGHT_NUMBER, state->height);
    SDL_SetBooleanProperty(properties, SDL_PROP_WINDOW_CREATE_RESIZABLE_BOOLEAN, true);
    SDL_SetBooleanProperty(properties, SDL_PROP_WINDOW_CREATE_HIGH_PIXEL_DENSITY_BOOLEAN, true);
    window = SDL_CreateWindowWithProperties(properties);
    SDL_DestroyProperties(properties);
    if (!window) return;
    open_windows++;
    state->system.window = window;
    renderer = SDL_CreateRenderer(window, NULL);
    state->system.renderer = renderer;
    if (renderer) state->system.texture = SDL_CreateTexture(renderer, SDL_PIXELFORMAT_XBGR8888, SDL_TEXTUREACCESS_STREAMING, state->width, state->height);
    if (!state->system.texture) { close_window(state); return; }
    SDL_SetTextureScaleMode((SDL_Texture *)state->system.texture, SDL_SCALEMODE_NEAREST);
    SDL_SetTextureBlendMode((SDL_Texture *)state->system.texture, SDL_BLENDMODE_NONE);
    SDL_SetPointerProperty(SDL_GetWindowProperties(window), "penguin", state);
    SDL_StartTextInput(window);
    SDL_RaiseWindow(window);
}
int penguin_bgi_open(penguin_bgi_state *state)
{
    if (!start()) return 0;
    state->mask = (unsigned char *)calloc((size_t)state->stride, (size_t)state->height);
    state->system.key = SDL_CreateSemaphore(0);
    if (!state->mask || !state->system.key) return 0;
    call(open_window, state);
    return state->system.window != NULL;
}
void penguin_bgi_shut(penguin_bgi_state *state)
{
    if (state->system.window) call(close_window, state);
    if (state->system.key) SDL_DestroySemaphore((SDL_Semaphore *)state->system.key);
    free(state->mask);
}

typedef struct { penguin_bgi_state *state; const char *text; SDL_Rect area; int value; } details;

static void show_window(void *argument)
{
    details *d = (details *)argument;
    if (!d->value) { SDL_HideWindow((SDL_Window *)d->state->system.window); return; }
    SDL_ShowWindow((SDL_Window *)d->state->system.window);
    present_all(d->state);
}
void penguin_bgi_show(penguin_bgi_state *state, int visible)
{
    details d = {state, NULL, {0, 0, 0, 0}, visible};
    call(show_window, &d);
}
static void redraw_window(void *argument)
{
    details *d = (details *)argument;
    SDL_Rect whole = {0, 0, d->state->width, d->state->height}, part;
    if (SDL_GetRectIntersection(&d->area, &whole, &part)) present(d->state, &part);
}
void penguin_bgi_redraw(penguin_bgi_state *state, int left, int top, int right, int bottom)
{
    details d = {state, NULL, {left, top, right - left, bottom - top}, 0};
    call(redraw_window, &d);
}
static void measure_window(void *argument)
{
    details *d = (details *)argument;
    int width = 0, height = 0, top = 0, left = 0, bottom = 0, right = 0;
#ifdef __APPLE__ /* SDL does not know the title bar here */
    id native = (id)SDL_GetPointerProperty(SDL_GetWindowProperties((SDL_Window *)d->state->system.window), SDL_PROP_WINDOW_COCOA_WINDOW_POINTER, NULL);
    if (native) {
        CGRect frame = ((CGRect (*)(id, SEL))objc_msgSend)(native, sel_registerName("frame"));
        d->area.w = (int)frame.size.width; d->area.h = (int)frame.size.height;
        return;
    }
#endif
    SDL_GetWindowSize((SDL_Window *)d->state->system.window, &width, &height);
    SDL_GetWindowBordersSize((SDL_Window *)d->state->system.window, &top, &left, &bottom, &right);
    d->area.w = width + left + right; d->area.h = height + top + bottom;
}
int penguin_bgi_outer(penguin_bgi_state *state, int horizontal)
{
    details d = {state, NULL, {0, 0, 0, 0}, 0};
    call(measure_window, &d);
    return horizontal ? d.area.w : d.area.h;
}
static void measure_screen(void *argument) { SDL_GetDisplayUsableBounds(SDL_GetPrimaryDisplay(), &((details *)argument)->area); }
int penguin_bgi_screen(int horizontal)
{
    details d = {NULL, NULL, {0, 0, 0, 0}, 0};
    if (start()) call(measure_screen, &d);
    return horizontal ? d.area.w : d.area.h;
}
void penguin_bgi_key_signal(penguin_bgi_state *state) { SDL_SignalSemaphore((SDL_Semaphore *)state->system.key); }
void penguin_bgi_key_wait(penguin_bgi_state *state) { SDL_WaitSemaphore((SDL_Semaphore *)state->system.key); }
void penguin_bgi_sleep(int milliseconds)
{
    struct timespec left = {milliseconds / 1000, milliseconds % 1000 * 1000000L};
    while (nanosleep(&left, &left) && errno == EINTR) {}
}

static void show_message(void *argument)
{
    details *d = (details *)argument;
    SDL_ShowSimpleMessageBox(SDL_MESSAGEBOX_ERROR, "BGI Error", d->text, (SDL_Window *)d->state->system.window);
}
void penguin_bgi_message(penguin_bgi_state *state, const char *text)
{
    details d = {state, text, {0, 0, 0, 0}, 0};
    if (start()) call(show_message, &d);
}

/* The dialog answers later, perhaps from another thread. */
typedef struct { penguin_bgi_state *state; char *name; int save; volatile int answer; } file_question; /* 1 chosen, 2 cancelled, 3 error */

static void SDLCALL file_chosen(void *argument, const char *const *files, int filter)
{
    file_question *q = (file_question *)argument;
    (void)filter;
    if (files && files[0]) penguin_bgi_name(q->name, files[0], PENGUIN_BGI_PATH);
    penguin_bgi_set(&q->answer, !files ? 3 : files[0] ? 1 : 2);
}
static void ask_file(void *argument)
{
    static const SDL_DialogFileFilter images[] = {{"Images", "bmp;gif;jpg;jpeg;png"}}, bitmaps[] = {{"BMP", "bmp"}};
    file_question *q = (file_question *)argument;
    SDL_Window *window = (SDL_Window *)q->state->system.window;
    if (q->save) SDL_ShowSaveFileDialog(file_chosen, q, window, bitmaps, 1, NULL);
    else SDL_ShowOpenFileDialog(file_chosen, q, window, images, 1, NULL, false);
}
int penguin_bgi_dialog(penguin_bgi_state *state, char *name, int save)
{
    file_question q = {state, name, save, 0};
    if (!start()) return 0;
    call(ask_file, &q);
    while (!q.answer) {
        if (pthread_equal(pthread_self(), window_thread)) SDL_PumpEvents();
        penguin_bgi_sleep(20);
    }
    if (q.answer == 3) penguin_bgi_error = grIOerror;
    return q.answer == 1;
}

unsigned *penguin_bgi_load(const char *file, int *width, int *height)
{
    int channels;
    stbi_uc *pixel, *image = stbi_load(file, width, height, &channels, 4);
    size_t i, total = image ? (size_t)*width * *height : 0;
    unsigned *out = (unsigned *)(void *)image; /* the same size: four bytes per pixel */
    for (i = 0; i < total; i++) { /* over black */
        unsigned red, green, blue, alpha;
        pixel = image + 4 * i;
        alpha = pixel[3];
        red = pixel[0] * alpha / 255; green = pixel[1] * alpha / 255; blue = pixel[2] * alpha / 255;
        red = red << 16 | green << 8 | blue;
        memcpy(out + i, &red, sizeof(red));
    }
    return out;
}

/* Inches as PDF points, without the decimal comma of some languages */
static void pdf_number(FILE *out, double inches)
{
    long long value = (long long)(inches * 7200 + (inches < 0 ? -.5 : .5));
    fprintf(out, "%s%lld.%02lld ", value < 0 ? "-" : "", (value < 0 ? -value : value) / 100, (value < 0 ? -value : value) % 100);
}
/* An A4 page with the drawing where the program wants it, opened in the system's
 * PDF viewer, which has a Print command. PENGUIN_PRINT_FILE (for the tests): the
 * file to write, without opening it. */
int penguin_bgi_print(penguin_bgi_state *state, const unsigned *pixels, int width, int height, const char *title,
                      double width_inches, double left_inches, double top_inches)
{
    const char *folder = getenv("TMPDIR"), *chosen = getenv("PENGUIN_PRINT_FILE");
    const unsigned char *letter = (const unsigned char *)title;
    char name[PENGUIN_BGI_PATH], address[PENGUIN_BGI_PATH + 8];
    long at[6], start, end;
    double high = width_inches * height / width;
    int file, i, code, done;
    size_t p, total = (size_t)width * height;
    FILE *out;
    (void)state;
    if (chosen) out = fopen(chosen, "wb");
    else {
        snprintf(name, sizeof(name), "%s/penguin-print-XXXXXX.pdf", folder && *folder == '/' ? folder : "/tmp");
        file = mkstemps(name, 4);
        out = file < 0 ? NULL : fdopen(file, "wb");
    }
    if (!out) return 0;
    fputs("%PDF-1.4\n", out);
    at[0] = ftell(out);
    fputs("1 0 obj\n<</Type/Catalog/Pages 2 0 R>>\nendobj\n", out);
    at[1] = ftell(out);
    fputs("2 0 obj\n<</Type/Pages/Kids[3 0 R]/Count 1>>\nendobj\n", out);
    at[2] = ftell(out);
    fputs("3 0 obj\n<</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]/Resources<</XObject<</I 4 0 R>>>>/Contents 5 0 R>>\nendobj\n", out);
    at[3] = ftell(out);
    fprintf(out, "4 0 obj\n<</Type/XObject/Subtype/Image/Width %d/Height %d/ColorSpace/DeviceRGB/BitsPerComponent 8/Length %zu>>\nstream\n",
            width, height, total * 3);
    for (p = 0; p < total; p++) {
        putc((int)(pixels[p] >> 16 & 255), out); putc((int)(pixels[p] >> 8 & 255), out); putc((int)(pixels[p] & 255), out);
    }
    fputs("\nendstream\nendobj\n", out);
    at[4] = ftell(out);
    fputs("5 0 obj\n<</Length 6 0 R>>\nstream\n", out);
    start = ftell(out);
    fputs("q ", out);
    pdf_number(out, width_inches); fputs("0 0 ", out); pdf_number(out, high);
    pdf_number(out, left_inches); pdf_number(out, 842 / 72. - top_inches - high);
    fputs("cm /I Do Q", out);
    end = ftell(out);
    fputs("\nendstream\nendobj\n", out);
    at[5] = ftell(out);
    fprintf(out, "6 0 obj\n%ld\nendobj\n", end - start);
    start = ftell(out);
    fputs("7 0 obj\n<</Producer(Penguin cpp)/Title<FEFF", out);
    while (*letter && (code = next_character(&letter)) >= 0) if (code < 0x10000) fprintf(out, "%04X", (unsigned)code);
    fputs(">>>\nendobj\n", out);
    end = ftell(out);
    fputs("xref\n0 8\n0000000000 65535 f \n", out);
    for (i = 0; i < 6; i++) fprintf(out, "%010ld 00000 n \n", at[i]);
    fprintf(out, "%010ld 00000 n \ntrailer\n<</Size 8/Root 1 0 R/Info 7 0 R>>\nstartxref\n%ld\n%%%%EOF\n", start, end);
    done = !ferror(out);
    if (fclose(out)) done = 0;
    if (!done || chosen) return done;
    snprintf(address, sizeof(address), "file://%s", name);
    return SDL_OpenURL(address);
}

/* ---- Text ---- */

extern const unsigned char penguin_font_mono[], penguin_font_sans[], penguin_font_serif[], penguin_font_end[];
static FT_Library library;
static struct { char name[PENGUIN_BGI_FACE]; FT_Face face; } faces[3 + PENGUIN_BGI_FONTS]; /* every name a program can use */
static struct {
    FT_Face face;
    penguin_bgi_typeface copy;
    int text[1024], length, ascent;
    FT_Fixed stretch;
} layout;

/* The file and the index in it of a font of the system */
static int find_font(const char *name, char *file, int size, int *index)
{
#ifdef __APPLE__
    int found = 0;
    CFStringRef wanted = CFStringCreateWithCString(NULL, name, kCFStringEncodingUTF8);
    CTFontDescriptorRef descriptor = wanted ? CTFontDescriptorCreateWithNameAndSize(wanted, 0) : NULL;
    CTFontRef font = descriptor ? CTFontCreateWithFontDescriptor(descriptor, 12, NULL) : NULL;
    CFURLRef url = font ? (CFURLRef)CTFontCopyAttribute(font, kCTFontURLAttribute) : NULL;
    (void)index;
    if (url) found = CFURLGetFileSystemRepresentation(url, true, (UInt8 *)file, size);
    if (url) CFRelease(url);
    if (font) CFRelease(font);
    if (descriptor) CFRelease(descriptor);
    if (wanted) CFRelease(wanted);
    return found;
#else
    int ends[2], status, used = 0, got;
    char *line;
    pid_t child;
    if (pipe(ends)) return 0;
    child = fork();
    if (!child) {
        dup2(ends[1], 1); close(ends[0]); close(ends[1]);
        execlp("fc-match", "fc-match", "-f", "%{file}\n%{index}", "--", name, (char *)NULL);
        _exit(127);
    }
    close(ends[1]);
    while (child > 0 && used < size - 1 && ((got = (int)read(ends[0], file + used, (size_t)(size - 1 - used))) > 0 || (got < 0 && errno == EINTR)))
        if (got > 0) used += got;
    file[used] = 0;
    close(ends[0]);
    while (child > 0 && waitpid(child, &status, 0) < 0 && errno == EINTR) {}
    line = strchr(file, '\n');
    if (!line) return 0;
    *line = 0;
    *index = atoi(line + 1);
    return *file != 0;
#endif
}

static FT_Face face_named(const char *name, int sans)
{
    char file[PENGUIN_BGI_PATH];
    int i, index = 0;
    FT_Face face = NULL;
    if (!library && FT_Init_FreeType(&library)) return NULL;
    for (i = 0; i < 3 + PENGUIN_BGI_FONTS && faces[i].face; i++) if (!strcmp(faces[i].name, name)) return faces[i].face;
    if (i == 3 + PENGUIN_BGI_FONTS) return faces[0].face;
    if (!strcmp(name, "Liberation Mono")) FT_New_Memory_Face(library, penguin_font_mono, penguin_font_sans - penguin_font_mono, 0, &face);
    else if (!strcmp(name, "Liberation Serif")) FT_New_Memory_Face(library, penguin_font_serif, penguin_font_end - penguin_font_serif, 0, &face);
    else if (strcmp(name, "Liberation Sans") && find_font(name, file, sizeof(file), &index)) FT_New_Face(library, file, index & 0xFFFF, &face);
    if (face && !FT_IS_SCALABLE(face)) { FT_Done_Face(face); face = NULL; }
    if (!face) FT_New_Memory_Face(library, sans ? penguin_font_sans : penguin_font_serif,
                                  sans ? penguin_font_serif - penguin_font_sans : penguin_font_end - penguin_font_serif, 0, &face);
    if (face) { penguin_bgi_name(faces[i].name, name, PENGUIN_BGI_FACE); faces[i].face = face; }
    return face;
}

/* Sources are normally UTF-8; older files keep working as Windows-1252. */
static int characters(const char *text, int *out, int size)
{
    static const unsigned short upper[32] = {
        0x20AC, 0x81, 0x201A, 0x192, 0x201E, 0x2026, 0x2020, 0x2021, 0x2C6, 0x2030, 0x160, 0x2039, 0x152, 0x8D, 0x17D, 0x8F,
        0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014, 0x2DC, 0x2122, 0x161, 0x203A, 0x153, 0x9D, 0x17E, 0x178};
    const unsigned char *in = (const unsigned char *)text;
    int length = 0, code = 0;
    while (*in && length < size && (code = next_character(&in)) >= 0) out[length++] = code;
    if (code >= 0) return length;
    in = (const unsigned char *)text;
    for (length = 0; *in && length < size; in++) out[length++] = *in >= 0x80 && *in < 0xA0 ? upper[*in - 0x80] : *in;
    return length;
}

/* Draws one character at the pen when mask is given; returns its advance. */
static int character(penguin_bgi_state *state, int code, int pen, int x, int y)
{
    FT_GlyphSlot slot = layout.face->glyph;
    int advance, row, column;
    if (FT_Load_Char(layout.face, (FT_ULong)code, FT_LOAD_NO_BITMAP | FT_LOAD_TARGET_MONO)) return 0;
    advance = (int)(FT_MulFix(slot->advance.x, layout.stretch) + 32) >> 6;
    if (layout.copy.bold) advance++;
    if (!state || slot->format != FT_GLYPH_FORMAT_OUTLINE) return advance;
    if (layout.copy.bold) FT_Outline_Embolden(&slot->outline, layout.face->size->metrics.y_ppem * 64 / 24);
    if (layout.copy.italic || layout.stretch != 0x10000) {
        FT_Matrix shape = {layout.stretch, layout.copy.italic ? 0x366A : 0, 0, 0x10000};
        FT_Outline_Transform(&slot->outline, &shape);
    }
    if (layout.copy.vertical) {
        FT_Matrix turn = {0, -0x10000, 0x10000, 0};
        FT_Outline_Transform(&slot->outline, &turn);
    }
    if (FT_Render_Glyph(slot, FT_RENDER_MODE_MONO)) return advance;
    if (layout.copy.vertical) { x += layout.ascent; y -= pen; } else { x += pen; y += layout.ascent; }
    for (row = 0; row < (int)slot->bitmap.rows; row++)
        for (column = 0; column < (int)slot->bitmap.width; column++) {
            int at_x = x + slot->bitmap_left + column, at_y = y - slot->bitmap_top + row;
            if (at_x >= 0 && at_y >= 0 && at_x < state->width && at_y < state->height &&
                slot->bitmap.buffer[row * slot->bitmap.pitch + (column >> 3)] >> (7 - (column & 7)) & 1)
                state->mask[(size_t)at_y * state->stride + at_x] = 1;
        }
    return advance;
}

int penguin_bgi_layout(penguin_bgi_state *state, const penguin_bgi_typeface *style, const char *text, int *width, int *height)
{
    TT_OS2 *table;
    int ascent, descent, average, wanted, i;
    layout.copy = *style;
    layout.length = characters(text, layout.text, 1024);
    layout.face = face_named(style->name, style->sans || style->fixed);
    if (!layout.face) { penguin_bgi_error = grNoFontMem; return 0; }
    table = (TT_OS2 *)FT_Get_Sfnt_Table(layout.face, FT_SFNT_OS2);
    ascent = table && table->usWinAscent ? table->usWinAscent : layout.face->ascender;
    descent = table && table->usWinAscent ? table->usWinDescent : -layout.face->descender;
    if (ascent + descent < 1 || !layout.face->units_per_EM) { penguin_bgi_error = grInvalidFont; return 0; }
    /* The height of the line, not of the letters: as in Windows */
    i = penguin_bgi_scale(layout.face->units_per_EM, style->height, ascent + descent);
    if (FT_Set_Pixel_Sizes(layout.face, 0, i > 0 ? (FT_UInt)i : 1)) { penguin_bgi_error = grNoFontMem; return 0; }
    layout.ascent = (int)(FT_MulFix(ascent, layout.face->size->metrics.y_scale) + 32) >> 6;
    *height = layout.ascent + ((int)(FT_MulFix(descent, layout.face->size->metrics.y_scale) + 32) >> 6);
    average = table && table->xAvgCharWidth > 0 ? (int)(FT_MulFix(table->xAvgCharWidth, layout.face->size->metrics.x_scale) + 32) >> 6 : *height / 2;
    if (average < 1) average = 1;
    wanted = style->width > 0 ? style->width : style->width < 0 ? penguin_bgi_user_width(state, average) : average;
    layout.stretch = FT_DivFix(wanted, average);
    *width = 0;
    for (i = 0; i < layout.length; i++) *width += character(NULL, layout.text[i], 0, 0, 0);
    return 1;
}
void penguin_bgi_stamp(penguin_bgi_state *state, int x, int y, int draw)
{
    int i, pen = 0;
    for (i = 0; draw && i < layout.length; i++) pen += character(state, layout.text[i], pen, x, y);
}
