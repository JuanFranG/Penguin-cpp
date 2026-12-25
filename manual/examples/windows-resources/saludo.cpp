// Una ventana de Windows con menu, dialogo e icono, que estan en recursos.rc.
#include <windows.h>
#include <string>
#include "recursos.h"
using namespace std;

wstring nombreUsuario;

INT_PTR CALLBACK procesarDialogo(HWND dialogo, UINT mensaje, WPARAM wParam, LPARAM)
{
    if (mensaje == WM_INITDIALOG) return TRUE;
    if (mensaje != WM_COMMAND) return FALSE;
    if (LOWORD(wParam) == IDOK) {
        wchar_t texto[100];
        GetDlgItemTextW(dialogo, IDC_NOMBRE, texto, 100);
        nombreUsuario = texto;
    }
    if (LOWORD(wParam) == IDOK || LOWORD(wParam) == IDCANCEL) EndDialog(dialogo, LOWORD(wParam));
    return TRUE;
}

void pedirNombre(HWND ventana)
{
    if (DialogBoxW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDD_NOMBRE), ventana, procesarDialogo) == IDOK)
        InvalidateRect(ventana, nullptr, TRUE);
}

LRESULT CALLBACK procesarVentana(HWND ventana, UINT mensaje, WPARAM wParam, LPARAM lParam)
{
    switch (mensaje) {
    case WM_COMMAND:
        if (LOWORD(wParam) == IDM_SALUDAR) pedirNombre(ventana);
        if (LOWORD(wParam) == IDM_SALIR) DestroyWindow(ventana);
        return 0;
    case WM_KEYDOWN:
        if (wParam == VK_F2) pedirNombre(ventana);
        return 0;
    case WM_PAINT: {
        PAINTSTRUCT dibujo;
        RECT zona;
        HDC dc = BeginPaint(ventana, &dibujo);
        GetClientRect(ventana, &zona);
        wstring saludo = nombreUsuario.empty() ? L"Elige Archivo > Saludar" : L"Hola, " + nombreUsuario;
        DrawTextW(dc, saludo.c_str(), -1, &zona, DT_CENTER | DT_VCENTER | DT_SINGLELINE);
        EndPaint(ventana, &dibujo);
        return 0;
    }
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcW(ventana, mensaje, wParam, lParam);
}

int WINAPI WinMain(HINSTANCE instancia, HINSTANCE, LPSTR, int mostrar)
{
    WNDCLASSW clase = {};
    clase.lpfnWndProc = procesarVentana;
    clase.hInstance = instancia;
    clase.hIcon = LoadIconW(instancia, MAKEINTRESOURCEW(IDI_PENGUIN));
    clase.hCursor = LoadCursorW(nullptr, (LPCWSTR)IDC_ARROW);
    clase.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
    clase.lpszMenuName = MAKEINTRESOURCEW(IDM_PRINCIPAL);
    clase.lpszClassName = L"VentanaSaludo";
    RegisterClassW(&clase);

    HWND ventana = CreateWindowW(clase.lpszClassName, L"Recursos de Windows", WS_OVERLAPPEDWINDOW,
                                 CW_USEDEFAULT, CW_USEDEFAULT, 420, 260, nullptr, nullptr, instancia, nullptr);
    ShowWindow(ventana, mostrar);

    MSG mensaje;
    while (GetMessageW(&mensaje, nullptr, 0, 0) > 0) {
        TranslateMessage(&mensaje);
        DispatchMessageW(&mensaje);
    }
    return 0;
}
