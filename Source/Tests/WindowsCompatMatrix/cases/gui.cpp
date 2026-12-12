// A small Win32 window: class, message loop, timer, GDI drawing read back, MessageBox.
#include <windows.h>
#include "check.h"

static int timerTicks = 0, painted = 0;
static COLORREF pixel = CLR_INVALID;

static LRESULT CALLBACK WndProc(HWND w, UINT msg, WPARAM wp, LPARAM lp)
{
    switch (msg) {
    case WM_PAINT: {
        PAINTSTRUCT ps;
        HDC dc = BeginPaint(w, &ps);
        HBRUSH red = CreateSolidBrush(RGB(255, 0, 0));
        RECT r = {10, 10, 60, 60};
        FillRect(dc, &r, red);
        DeleteObject(red);
        TextOutA(dc, 70, 20, "Penguin", 7);
        Rectangle(dc, 10, 70, 60, 100);
        Ellipse(dc, 70, 70, 120, 100);
        MoveToEx(dc, 0, 110, NULL); LineTo(dc, 150, 110);
        EndPaint(w, &ps);
        painted++;
        return 0;
    }
    case WM_TIMER:
        if (++timerTicks == 3) {
            HDC dc = GetDC(w);
            pixel = GetPixel(dc, 30, 30);
            ReleaseDC(w, dc);
            KillTimer(w, 1);
            DestroyWindow(w);
        }
        return 0;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcA(w, msg, wp, lp);
}

// Closes the message box shortly after it appears, as a user would.
static DWORD WINAPI closer(LPVOID)
{
    for (int i = 0; i < 100; ++i) {
        Sleep(100);
        HWND box = FindWindowA(NULL, "Penguin matrix");
        if (box) { PostMessageA(box, WM_COMMAND, IDOK, 0); return 1; }
    }
    return 0;
}

int main()
{
    HINSTANCE inst = GetModuleHandleA(NULL);
    WNDCLASSA wc = {};
    wc.lpfnWndProc = WndProc;
    wc.hInstance = inst;
    wc.lpszClassName = "PenguinMatrix";
    wc.hbrBackground = (HBRUSH)GetStockObject(WHITE_BRUSH);
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    CHECK("gui.RegisterClassA", RegisterClassA(&wc) != 0);
    HWND w = CreateWindowExA(0, "PenguinMatrix", "Penguin matrix window", WS_OVERLAPPEDWINDOW,
                             100, 100, 320, 240, NULL, NULL, inst, NULL);
    CHECK("gui.CreateWindowExA", w != NULL);
    if (!w) return matrix_done();
    ShowWindow(w, SW_SHOW);
    UpdateWindow(w);
    CHECK("gui.SetTimer", SetTimer(w, 1, 100, NULL) != 0);

    MSG msg;
    DWORD start = GetTickCount();
    while (GetMessageA(&msg, NULL, 0, 0) > 0) {
        TranslateMessage(&msg);
        DispatchMessageA(&msg);
        if (GetTickCount() - start > 15000) break;
    }
    CHECK("gui.message_loop_quit", msg.message == WM_QUIT);
    CHECK("gui.WM_PAINT", painted > 0);
    CHECK("gui.WM_TIMER", timerTicks >= 3);
    printf("INFO gui.GetPixel value=0x%06lx\n", (unsigned long)pixel);
    CHECK("gui.FillRect_GetPixel", pixel == RGB(255, 0, 0));

    HANDLE t = CreateThread(NULL, 0, closer, NULL, 0, NULL);
    int answer = MessageBoxA(NULL, "Matrix message", "Penguin matrix", MB_OK);
    DWORD closed = 0;
    WaitForSingleObject(t, 12000); GetExitCodeThread(t, &closed); CloseHandle(t);
    CHECK("gui.MessageBoxA", answer == IDOK && closed == 1);
    return matrix_done();
}
