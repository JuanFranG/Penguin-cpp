// Files and folders: Win32, C stdio, fstream and std::filesystem, with an accented name.
#include <windows.h>
#include <stdio.h>
#include <string.h>
#include <fstream>
#include <filesystem>
#include <string>
#include "check.h"

int main()
{
    char exe[MAX_PATH] = "";
    CHECK("files.GetModuleFileNameA", GetModuleFileNameA(NULL, exe, MAX_PATH) > 0 && strstr(exe, ".exe"));
    char cwd[MAX_PATH] = "";
    CHECK("files.GetCurrentDirectoryA", GetCurrentDirectoryA(MAX_PATH, cwd) > 0);

    CreateDirectoryA("matrix_dir", NULL);
    CHECK("files.CreateDirectoryA", GetFileAttributesA("matrix_dir") & FILE_ATTRIBUTE_DIRECTORY);

    HANDLE h = CreateFileA("matrix_dir\\win32.txt", GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
    DWORD n = 0;
    BOOL wrote = h != INVALID_HANDLE_VALUE && WriteFile(h, "hola", 4, &n, NULL) && n == 4;
    if (h != INVALID_HANDLE_VALUE) CloseHandle(h);
    CHECK("files.CreateFileA_WriteFile", wrote);

    char buf[16] = "";
    h = CreateFileA("matrix_dir\\win32.txt", GENERIC_READ, 0, NULL, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, NULL);
    BOOL read = h != INVALID_HANDLE_VALUE && ReadFile(h, buf, sizeof buf - 1, &n, NULL) && n == 4;
    if (h != INVALID_HANDLE_VALUE) CloseHandle(h);
    CHECK("files.ReadFile", read && strcmp(buf, "hola") == 0);

    FILE *f = fopen("matrix_dir\\stdio.txt", "w");
    if (f) { fprintf(f, "42\n"); fclose(f); }
    int v = 0;
    f = fopen("matrix_dir\\stdio.txt", "r");
    if (f) { fscanf(f, "%d", &v); fclose(f); }
    CHECK("files.fopen_fprintf_fscanf", v == 42);

    { std::ofstream o("matrix_dir/fstream.txt"); o << "linea uno\nlinea dos\n"; }
    std::ifstream in("matrix_dir/fstream.txt");
    std::string l1, l2;
    std::getline(in, l1); std::getline(in, l2);
    in.close();  // Windows refuses to delete an open file
    CHECK("files.fstream", l1 == "linea uno" && l2 == "linea dos");

    // UTF-8 source name through the narrow API: depends on the active code page.
    f = fopen("matrix_dir\\año.txt", "w");
    if (f) fclose(f);
    printf("INFO files.fopen_accented_name opened=%d\n", f != NULL);
    std::filesystem::path wide = std::filesystem::path(L"matrix_dir") / L"canción.txt";
    { std::ofstream o(wide); o << "x"; }
    CHECK("files.filesystem_wide_accented", std::filesystem::exists(wide));

    WIN32_FIND_DATAA fd;
    int found = 0;
    HANDLE fh = FindFirstFileA("matrix_dir\\*.txt", &fd);
    if (fh != INVALID_HANDLE_VALUE) { do found++; while (FindNextFileA(fh, &fd)); FindClose(fh); }
    printf("INFO files.FindFirstFileA count=%d\n", found);
    CHECK("files.FindFirstFileA_FindNextFileA", found >= 4);

    int listed = 0;
    for (auto &e : std::filesystem::directory_iterator("matrix_dir")) { (void)e; listed++; }
    CHECK("files.filesystem_directory_iterator", listed >= 4);

    std::error_code ec;
    std::filesystem::remove_all("matrix_dir", ec);
    CHECK("files.filesystem_remove_all", !ec && !std::filesystem::exists("matrix_dir"));
    CHECK("files.DeleteFileA_missing", !DeleteFileA("matrix_dir\\none.txt"));
    return matrix_done();
}
