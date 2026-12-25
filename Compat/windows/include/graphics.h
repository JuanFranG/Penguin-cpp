/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. graphics.h for the Windows target: the window, the
 * text, the image files and the dialogs, with the Windows API. The drawing is in
 * common/include/penguin/bgi.h. Header only, so no libbgi to link.
 */
#ifndef PENGUIN_WINDOWS_GRAPHICS_H
#define PENGUIN_WINDOWS_GRAPHICS_H
#pragma GCC system_header
#include <conio.h> /* before the getch/kbhit names of bgi.h replace its own */
/* Only what is needed: leave windows.h and winsock2.h available afterwards. */
#include <windef.h>
#include <winbase.h>
#include <wingdi.h>
#include <winuser.h>
#include <winnls.h>
#include <commdlg.h> /* structures only: the library is loaded when a dialog is asked for */

typedef struct {
    HWND window;
    HANDLE thread, ready, key_ready;
    DWORD thread_id;
    HDC dc;               /* its bitmap is the mask of the text */
    HBITMAP bitmap;
    HGDIOBJ old_bitmap, old_font;
    WCHAR text[1024];
    int length;
} penguin_bgi_system;
#define PENGUIN_BGI_SYSTEM static __inline
#define PENGUIN_BGI_PATH MAX_PATH
#include "../../common/include/penguin/bgi.h"

/* ---- Window thread ---- */

static __inline void penguin_bgi_header(BITMAPINFOHEADER *header, int width, int height, int bits)
{
    ZeroMemory(header, sizeof(*header));
    header->biSize = sizeof(*header);
    header->biWidth = width;
    header->biHeight = -height;
    header->biPlanes = 1;
    header->biBitCount = (WORD)bits;
}

static __inline LRESULT CALLBACK penguin_bgi_procedure(HWND window, UINT message, WPARAM w, LPARAM l)
{
    penguin_bgi_state *state = (penguin_bgi_state *)GetWindowLongPtrA(window, GWLP_USERDATA);
    if (message == WM_NCCREATE) {
        state = (penguin_bgi_state *)((CREATESTRUCTA *)l)->lpCreateParams;
        SetWindowLongPtrA(window, GWLP_USERDATA, (LONG_PTR)state);
    }
    if (!state) return DefWindowProcA(window, message, w, l);
    if (message >= WM_MOUSEFIRST && message <= WM_MOUSELAST) {
        int x = (short)LOWORD(l), y = (short)HIWORD(l);
        if (message == WM_MOUSEWHEEL || message == WM_MOUSEHWHEEL) { x = state->mouse_x; y = state->mouse_y; } /* these give screen coordinates */
        penguin_bgi_mouse(state, message, x, y);
    }
    switch (message) {
    case WM_TIMER:
        if (!state->manual && penguin_bgi_set(&state->dirty, 0)) InvalidateRect(window, NULL, FALSE);
        return 0;
    case WM_ERASEBKGND:
        return 1;
    case WM_PAINT: {
        /* Rows are converted in bands, so no full-size buffer is needed. */
        static const int rows = 16;
        DWORD line[16 * 512];
        BITMAPINFO info;
        PAINTSTRUCT paint;
        RECT client;
        HDC dc = BeginPaint(window, &paint);
        const unsigned *page = state->pages[state->visible];
        int x, y, i, j, width, height;
        for (y = 0; page && y < state->height; y += rows)
            for (x = 0; x < state->width; x += 512) {
                width = state->width - x < 512 ? state->width - x : 512;
                height = state->height - y < rows ? state->height - y : rows;
                for (j = 0; j < height; j++)
                    for (i = 0; i < width; i++) {
                        COLORREF c = penguin_bgi_shown(state, page[(size_t)(y + j) * state->stride + x + i]);
                        line[j * width + i] = (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255);
                    }
                penguin_bgi_header(&info.bmiHeader, width, height, 32);
                SetDIBitsToDevice(dc, x, y, (DWORD)width, (DWORD)height, 0, 0, 0, (UINT)height, line, &info, DIB_RGB_COLORS);
            }
        /* A window made larger than the drawing */
        GetClientRect(window, &client);
        PatBlt(dc, state->width, 0, client.right - state->width, client.bottom, BLACKNESS);
        PatBlt(dc, 0, state->height, client.right, client.bottom - state->height, BLACKNESS);
        EndPaint(window, &paint);
        return 0;
    }
    case WM_SIZE:
        if (w != SIZE_MINIMIZED && state->system.ready && (LOWORD(l) != state->width || HIWORD(l) != state->height))
            penguin_bgi_set(&state->resized, 1);
        break;
    case WM_CHAR:
        penguin_bgi_push(state, (int)w);
        return 0;
    case WM_KEYDOWN: { /* like DOS: a 0, then the scan code */
        int code = 0;
        switch (w) {
        case VK_HOME: code = 71; break;
        case VK_UP: code = 72; break;
        case VK_PRIOR: code = 73; break;
        case VK_LEFT: code = 75; break;
        case VK_RIGHT: code = 77; break;
        case VK_END: code = 79; break;
        case VK_DOWN: code = 80; break;
        case VK_NEXT: code = 81; break;
        case VK_INSERT: code = 82; break;
        case VK_DELETE: code = 83; break;
        default: if (w >= VK_F1 && w <= VK_F10) code = 59 + (int)(w - VK_F1);
        }
        if (!code) break;
        penguin_bgi_push(state, 0);
        penguin_bgi_push(state, code);
        return 0;
    }
    case WM_CLOSE:
        if (!state->exit_on_close) return 0;
        /* Not exit(): the program's thread may be inside the C library. */
        fflush(stdout);
        if (penguin_bgi_program.save_profile) penguin_bgi_program.save_profile();
        ExitProcess(0);
    case WM_APP: /* closegraph */
        DestroyWindow(window);
        return 0;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcA(window, message, w, l);
}

static __inline DWORD WINAPI penguin_bgi_thread(LPVOID own)
{
    const DWORD style = WS_OVERLAPPEDWINDOW;
    penguin_bgi_state *state = (penguin_bgi_state *)own;
    RECT area;
    MSG message;
    WNDCLASSA type;
    ZeroMemory(&type, sizeof(type));
    type.lpfnWndProc = penguin_bgi_procedure;
    type.hInstance = GetModuleHandleA(NULL);
    type.hCursor = LoadCursorA(NULL, (LPCSTR)IDC_ARROW);
    type.lpszClassName = "PenguinBGI";
    RegisterClassA(&type); /* already registered after closegraph: harmless */
    SetRect(&area, 0, 0, state->width, state->height);
    AdjustWindowRect(&area, style, FALSE);
    state->system.window = CreateWindowExA(0, "PenguinBGI", state->title, style, state->left, state->top,
        area.right - area.left, area.bottom - area.top, NULL, NULL, type.hInstance, state);
    if (state->system.window) {
        SetTimer(state->system.window, 1, 15, NULL);
        ShowWindow(state->system.window, SW_SHOWNORMAL);
        SetForegroundWindow(state->system.window);
    }
    SetEvent(state->system.ready);
    if (state->system.window)
        while (GetMessageA(&message, NULL, 0, 0) > 0) {
            TranslateMessage(&message);
            DispatchMessageA(&message);
        }
    return 0;
}

static __inline int penguin_bgi_open(penguin_bgi_state *state)
{
    struct { BITMAPINFOHEADER header; RGBQUAD colors[2]; } info;
    void *mask = NULL;
    penguin_bgi_header(&info.header, state->width, state->height, 8);
    info.header.biClrUsed = 2;
    ZeroMemory(info.colors, sizeof(info.colors));
    info.colors[1].rgbRed = info.colors[1].rgbGreen = info.colors[1].rgbBlue = 255;
    state->system.dc = CreateCompatibleDC(NULL);
    state->system.bitmap = CreateDIBSection(NULL, (BITMAPINFO *)&info, DIB_RGB_COLORS, &mask, NULL, 0);
    state->system.ready = CreateEventA(NULL, FALSE, FALSE, NULL);
    state->system.key_ready = CreateEventA(NULL, FALSE, FALSE, NULL);
    if (!state->system.dc || !state->system.bitmap || !mask || !state->system.ready || !state->system.key_ready) return 0;
    state->system.old_bitmap = SelectObject(state->system.dc, state->system.bitmap);
    state->mask = (unsigned char *)mask;
    state->system.thread = CreateThread(NULL, 0, penguin_bgi_thread, state, 0, &state->system.thread_id);
    if (state->system.thread) WaitForSingleObject(state->system.ready, INFINITE);
    return state->system.window != NULL;
}
static __inline void penguin_bgi_shut(penguin_bgi_state *state)
{
    if (state->system.window) PostMessageA(state->system.window, WM_APP, 0, 0);
    if (state->system.thread) {
        /* A mouse handler runs in the window's own thread: it cannot wait for itself. */
        if (state->system.thread_id != GetCurrentThreadId()) WaitForSingleObject(state->system.thread, INFINITE);
        CloseHandle(state->system.thread);
    }
    if (state->system.dc) {
        if (state->system.old_bitmap) SelectObject(state->system.dc, state->system.old_bitmap);
        DeleteDC(state->system.dc);
    }
    if (state->system.bitmap) DeleteObject(state->system.bitmap);
    if (state->system.ready) CloseHandle(state->system.ready);
    if (state->system.key_ready) CloseHandle(state->system.key_ready);
}
static __inline void penguin_bgi_show(penguin_bgi_state *state, int visible) { ShowWindow(state->system.window, visible ? SW_SHOW : SW_HIDE); }
static __inline void penguin_bgi_redraw(penguin_bgi_state *state, int left, int top, int right, int bottom)
{
    RECT area;
    SetRect(&area, left, top, right, bottom);
    RedrawWindow(state->system.window, &area, NULL, RDW_INVALIDATE | RDW_UPDATENOW);
}
static __inline int penguin_bgi_outer(penguin_bgi_state *state, int horizontal)
{
    RECT area = {0, 0, 0, 0};
    GetWindowRect(state->system.window, &area);
    return (int)(horizontal ? area.right - area.left : area.bottom - area.top);
}
static __inline int penguin_bgi_screen(int horizontal) { return GetSystemMetrics(horizontal ? SM_CXFULLSCREEN : SM_CYFULLSCREEN); }
static __inline void penguin_bgi_key_signal(penguin_bgi_state *state) { SetEvent(state->system.key_ready); }
static __inline void penguin_bgi_key_wait(penguin_bgi_state *state) { WaitForSingleObject(state->system.key_ready, INFINITE); }
static __inline void penguin_bgi_sleep(int milliseconds) { Sleep((DWORD)milliseconds); }

/* ---- Text ---- */

/* Sources are normally UTF-8; older files keep working as Windows-1252. */
static __inline int penguin_bgi_wide(const char *text, WCHAR *wide, int size)
{
    int length = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, text, -1, wide, size);
    if (!length) length = MultiByteToWideChar(1252, 0, text, -1, wide, size);
    if (!length) penguin_bgi_error = grError;
    return length ? length - 1 : 0;
}

static __inline HFONT penguin_bgi_select(penguin_bgi_state *state, const LOGFONTA *font)
{
    HFONT handle = CreateFontIndirectA(font);
    if (handle) state->system.old_font = SelectObject(state->system.dc, handle); else penguin_bgi_error = grNoFontMem;
    return handle;
}
static __inline int penguin_bgi_layout(penguin_bgi_state *state, const penguin_bgi_typeface *face, const char *text, int *width, int *height)
{
    LOGFONTA font;
    TEXTMETRICA metrics;
    SIZE size = {0, 0};
    state->system.length = penguin_bgi_wide(text, state->system.text, 1024);
    if (!state->system.length) return 0;
    ZeroMemory(&font, sizeof(font));
    font.lfCharSet = DEFAULT_CHARSET;
    font.lfQuality = NONANTIALIASED_QUALITY; /* a pixel belongs to the text or not */
    font.lfWeight = face->bold ? FW_BOLD : FW_NORMAL;
    font.lfItalic = (BYTE)face->italic;
    font.lfEscapement = font.lfOrientation = face->vertical ? 900 : 0;
    font.lfHeight = face->height; font.lfWidth = face->width > 0 ? face->width : 0;
    /* Where Liberation is missing, Windows picks a similar font from these. */
    font.lfPitchAndFamily = (BYTE)(face->fixed ? FIXED_PITCH | FF_MODERN : VARIABLE_PITCH | (face->sans ? FF_SWISS : FF_ROMAN));
    lstrcpynA(font.lfFaceName, face->name, LF_FACESIZE);
    if (!penguin_bgi_select(state, &font)) return 0;
    if (face->width < 0 && GetTextMetricsA(state->system.dc, &metrics)) {
        font.lfWidth = penguin_bgi_user_width(state, (int)metrics.tmAveCharWidth);
        DeleteObject(SelectObject(state->system.dc, state->system.old_font));
        if (!penguin_bgi_select(state, &font)) return 0;
    }
    GetTextExtentPoint32W(state->system.dc, state->system.text, state->system.length, &size);
    *width = (int)size.cx; *height = (int)size.cy;
    return 1;
}
static __inline void penguin_bgi_stamp(penguin_bgi_state *state, int x, int y, int draw)
{
    if (draw) {
        SetBkMode(state->system.dc, TRANSPARENT);
        SetTextColor(state->system.dc, RGB(255, 255, 255));
        TextOutW(state->system.dc, x, y, state->system.text, state->system.length);
        GdiFlush(); /* before reading the bitmap */
    }
    DeleteObject(SelectObject(state->system.dc, state->system.old_font));
}

/* ---- Dialogs, image files and printer ---- */

static __inline void penguin_bgi_message(penguin_bgi_state *state, const char *text)
{
    MessageBoxA(state->system.window, text, "BGI Error", MB_OK | MB_ICONERROR);
}
static __inline int penguin_bgi_dialog(penguin_bgi_state *state, char *name, int save)
{
    OPENFILENAMEA dialog;
    HMODULE library;
    BOOL(WINAPI *ask)(OPENFILENAMEA *) = NULL;
    BOOL done;
    library = LoadLibraryA("comdlg32.dll");
    if (library) *(FARPROC *)&ask = GetProcAddress(library, save ? "GetSaveFileNameA" : "GetOpenFileNameA");
    if (!ask) { penguin_bgi_error = grIOerror; return 0; }
    ZeroMemory(&dialog, sizeof(dialog));
    dialog.lStructSize = sizeof(dialog);
    dialog.hwndOwner = state->system.window;
    dialog.lpstrFilter = save ? "BMP\0*.bmp\0" : "Images\0*.bmp;*.gif;*.jpg;*.jpeg;*.png\0";
    dialog.lpstrDefExt = "bmp";
    dialog.lpstrFile = name; dialog.nMaxFile = MAX_PATH;
    dialog.Flags = OFN_NOCHANGEDIR | OFN_HIDEREADONLY | (save ? OFN_OVERWRITEPROMPT : OFN_FILEMUSTEXIST);
    *name = 0;
    done = ask(&dialog);
    FreeLibrary(library);
    return done;
}
/* Through GDI+ */
static __inline unsigned *penguin_bgi_load(const char *file, int *width, int *height)
{
    struct { UINT32 version; void *callback; BOOL no_thread, no_codecs; } input = {1, NULL, FALSE, FALSE};
    int(WINAPI *start)(ULONG_PTR *, const void *, void *);
    void(WINAPI *stop)(ULONG_PTR);
    int(WINAPI *open)(const WCHAR *, void **);
    int(WINAPI *convert)(void *, HBITMAP *, DWORD);
    int(WINAPI *dispose)(void *);
    HMODULE library;
    ULONG_PTR token = 0;
    void *image = NULL;
    HBITMAP picture = NULL;
    BITMAP size;
    BITMAPINFO info;
    WCHAR wide[MAX_PATH];
    unsigned *pixels = NULL;
    if (!MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, file, -1, wide, MAX_PATH)) MultiByteToWideChar(1252, 0, file, -1, wide, MAX_PATH);
    library = LoadLibraryA("gdiplus.dll");
    if (!library) return NULL;
    *(FARPROC *)&start = GetProcAddress(library, "GdiplusStartup");
    *(FARPROC *)&stop = GetProcAddress(library, "GdiplusShutdown");
    *(FARPROC *)&open = GetProcAddress(library, "GdipCreateBitmapFromFile");
    *(FARPROC *)&convert = GetProcAddress(library, "GdipCreateHBITMAPFromBitmap");
    *(FARPROC *)&dispose = GetProcAddress(library, "GdipDisposeImage");
    if (start && stop && open && convert && dispose && !start(&token, &input, NULL)) {
        if (!open(wide, &image)) { convert(image, &picture, 0xFF000000); dispose(image); }
        stop(token);
    }
    FreeLibrary(library);
    if (picture && GetObjectA(picture, sizeof(size), &size) && size.bmWidth > 0 && size.bmHeight > 0) {
        HDC dc = CreateCompatibleDC(NULL);
        *width = (int)size.bmWidth; *height = (int)size.bmHeight;
        penguin_bgi_header(&info.bmiHeader, *width, *height, 32);
        pixels = (unsigned *)__builtin_malloc((size_t)*width * *height * sizeof(unsigned));
        if (!dc || !pixels || !GetDIBits(dc, picture, 0, (UINT)*height, pixels, &info, DIB_RGB_COLORS)) {
            __builtin_free(pixels);
            pixels = NULL;
        }
        if (dc) DeleteDC(dc);
    }
    if (picture) DeleteObject(picture);
    return pixels;
}
static __inline int penguin_bgi_print(penguin_bgi_state *state, const unsigned *pixels, int width, int height, const char *title,
                                      double width_inches, double left_inches, double top_inches)
{
    PRINTDLGA dialog;
    DOCINFOA document;
    BITMAPINFO info;
    HMODULE library = LoadLibraryA("comdlg32.dll");
    BOOL(WINAPI *ask)(PRINTDLGA *) = NULL;
    DWORD(WINAPI *failed)(void) = NULL;
    int done = 1; /* cancelling is not an error */
    char file[MAX_PATH]; /* for the tests: a full path to print to, without asking */
    if (!GetEnvironmentVariableA("PENGUIN_PRINT_FILE", file, sizeof(file))) *file = 0;
    if (library) {
        *(FARPROC *)&ask = GetProcAddress(library, "PrintDlgA");
        *(FARPROC *)&failed = GetProcAddress(library, "CommDlgExtendedError");
    }
    ZeroMemory(&dialog, sizeof(dialog));
    dialog.lStructSize = sizeof(dialog);
    dialog.hwndOwner = state->system.window;
    dialog.Flags = PD_RETURNDC | (*file ? PD_RETURNDEFAULT : PD_NOPAGENUMS | PD_NOSELECTION);
    if (!ask) done = 0;
    else if (!ask(&dialog)) done = failed ? !failed() : 1; /* or the user cancelled */
    else if (!dialog.hDC) done = 0; /* the driver of the printer does not work */
    else {
        int dpi_x = GetDeviceCaps(dialog.hDC, LOGPIXELSX), dpi_y = GetDeviceCaps(dialog.hDC, LOGPIXELSY);
        ZeroMemory(&document, sizeof(document));
        document.cbSize = sizeof(document);
        document.lpszDocName = title;
        document.lpszOutput = *file ? file : NULL;
        penguin_bgi_header(&info.bmiHeader, width, height, 32);
        if (StartDocA(dialog.hDC, &document) > 0) {
            StartPage(dialog.hDC);
            /* from the edge of the paper, not from where the printer reaches */
            StretchDIBits(dialog.hDC, (int)(left_inches * dpi_x) - GetDeviceCaps(dialog.hDC, PHYSICALOFFSETX),
                          (int)(top_inches * dpi_y) - GetDeviceCaps(dialog.hDC, PHYSICALOFFSETY), (int)(width_inches * dpi_x),
                          (int)(width_inches * dpi_y * height / width), 0, 0, width, height, pixels, &info, DIB_RGB_COLORS, SRCCOPY);
            EndPage(dialog.hDC);
            EndDoc(dialog.hDC);
        } else done = 0;
        DeleteDC(dialog.hDC);
    }
    if (dialog.hDevMode) GlobalFree(dialog.hDevMode);
    if (dialog.hDevNames) GlobalFree(dialog.hDevNames);
    if (library) FreeLibrary(library);
    return done;
}
#endif
