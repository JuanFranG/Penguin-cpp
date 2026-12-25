// Uses the example with resources as a person would: its menu, its dialog and its
// icon, from another process. argv[1]: the program. Also reads its version.
#include <windows.h>
#include <cstdio>
#include <string>
#include <vector>
#include "check.h"
using namespace std;

static HWND wait_window(const wchar_t *type, const wchar_t *title)
{
    for (int i = 0; i < 100; i++) { HWND w = FindWindowW(type, title); if (w && IsWindowVisible(w)) return w; Sleep(50); }
    return nullptr;
}
static string text_of(HMENU menu, UINT item)
{
    wchar_t text[100] = L""; char utf8[300] = "";
    GetMenuStringW(menu, item, text, 100, MF_BYCOMMAND);
    WideCharToMultiByte(CP_UTF8, 0, text, -1, utf8, 300, nullptr, nullptr);
    return utf8;
}
int main(int argc, char **argv)
{
    if (argc < 2) return 1;
    HMODULE file = LoadLibraryExA(argv[1], nullptr, LOAD_LIBRARY_AS_DATAFILE);
    CHECK("resources.named_icon_first", FindResourceA(file, "A", (LPCSTR)RT_GROUP_ICON) != nullptr);
    // As Explorer does. Wine 11.0 does not give the icon of a window to another process
    ICONINFO icon = {};
    BITMAP picture = {};
    CHECK("resources.icon", GetIconInfo(ExtractIconA(nullptr, argv[1], 0), &icon) && GetObjectA(icon.hbmColor, sizeof picture, &picture) && picture.bmWidth == 32);
    HRSRC manifest = FindResourceA(file, MAKEINTRESOURCEA(1), (LPCSTR)RT_MANIFEST);
    string xml = manifest ? string((const char *)LockResource(LoadResource(file, manifest)), SizeofResource(file, manifest)) : "";
    CHECK("resources.manifest", xml.find("Common-Controls\"") != string::npos && xml.find("<?xml version=\"1.0\"") == 0 && xml.find("</assembly>") != string::npos);
    HMENU menu = LoadMenuA(file, MAKEINTRESOURCEA(100)); // GetMenu only works in the process of the window
    CHECK("resources.menu", GetMenuItemCount(menu) == 1 && text_of(menu, 101) == "&Saludar...\tF2" && text_of(menu, 102) == "Sa&lir");
    FreeLibrary(file);

    DWORD unused, size = GetFileVersionInfoSizeA(argv[1], &unused);
    vector<char> data(size + 1);
    void *value = nullptr; UINT length = 0;
    GetFileVersionInfoA(argv[1], 0, size, data.data());
    CHECK("resources.version_number", VerQueryValueA(data.data(), "\\", &value, &length) && ((VS_FIXEDFILEINFO *)value)->dwFileVersionMS == 0x10000);
    CHECK("resources.version_text", VerQueryValueA(data.data(), "\\StringFileInfo\\040904E4\\FileDescription", &value, &length) && string((char *)value) == "Ejemplo de recursos");

    STARTUPINFOA start = {}; PROCESS_INFORMATION process = {};
    start.cb = sizeof start;
    char path[MAX_PATH];
    GetFullPathNameA(argv[1], MAX_PATH, path, nullptr);
    string command = string("\"") + path + "\"";
    BOOL started = CreateProcessA(nullptr, &command[0], nullptr, nullptr, FALSE, 0, nullptr, nullptr, &start, &process);
    if (!started) printf("INFO CreateProcess error %lu\n", GetLastError());
    CHECK("resources.starts", started);
    HWND window = wait_window(L"VentanaSaludo", nullptr);
    CHECK("resources.window", window != nullptr);
    RECT outer, inner; // the menu bar makes the window taller than its caption and borders
    GetWindowRect(window, &outer); GetClientRect(window, &inner);
    RECT plain = inner, with_menu = inner;
    AdjustWindowRect(&plain, WS_OVERLAPPEDWINDOW, FALSE); AdjustWindowRect(&with_menu, WS_OVERLAPPEDWINDOW, TRUE);
    CHECK("resources.menu_bar", with_menu.bottom - with_menu.top > plain.bottom - plain.top && outer.bottom - outer.top == with_menu.bottom - with_menu.top);
    PostMessageW(window, WM_COMMAND, 101, 0);
    HWND dialog = wait_window(nullptr, L"\u00bfC\u00f3mo te llamas?");
    CHECK("resources.dialog_with_accents", dialog != nullptr);
    CHECK("resources.dialog_controls", GetDlgItem(dialog, 201) && GetDlgItem(dialog, IDOK) && GetDlgItem(dialog, IDCANCEL));
    SendDlgItemMessageW(dialog, 201, WM_SETTEXT, 0, (LPARAM)L"Ana");
    PostMessageW(dialog, WM_COMMAND, IDOK, 0);
    for (int i = 0; i < 100 && IsWindow(dialog); i++) Sleep(50);
    CHECK("resources.dialog_closes", !IsWindow(dialog) && IsWindowEnabled(window));
    PostMessageW(window, WM_COMMAND, 102, 0);
    CHECK("resources.menu_exit", WaitForSingleObject(process.hProcess, 10000) == WAIT_OBJECT_0);
    return matrix_done();
}
