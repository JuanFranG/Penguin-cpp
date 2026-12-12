// Registry under HKCU in the disposable prefix; the key is removed at the end.
#include <windows.h>
#include <string.h>
#include "check.h"

int main()
{
    HKEY key;
    LONG created = RegCreateKeyExA(HKEY_CURRENT_USER, "Software\\PenguinMatrix", 0, NULL, 0,
                                   KEY_ALL_ACCESS, NULL, &key, NULL);
    CHECK("registry.RegCreateKeyExA", created == ERROR_SUCCESS);
    if (created != ERROR_SUCCESS) return matrix_done();
    DWORD v = 1234;
    CHECK("registry.RegSetValueExA_dword", RegSetValueExA(key, "numero", 0, REG_DWORD, (BYTE *)&v, sizeof v) == ERROR_SUCCESS);
    CHECK("registry.RegSetValueExA_string", RegSetValueExA(key, "texto", 0, REG_SZ, (const BYTE *)"hola", 5) == ERROR_SUCCESS);
    RegCloseKey(key);

    DWORD out = 0, size = sizeof out;
    CHECK("registry.RegGetValueA_dword", RegGetValueA(HKEY_CURRENT_USER, "Software\\PenguinMatrix", "numero",
                                                     RRF_RT_REG_DWORD, NULL, &out, &size) == ERROR_SUCCESS && out == 1234);
    char text[16] = ""; size = sizeof text;
    CHECK("registry.RegGetValueA_string", RegGetValueA(HKEY_CURRENT_USER, "Software\\PenguinMatrix", "texto",
                                                      RRF_RT_REG_SZ, NULL, text, &size) == ERROR_SUCCESS && strcmp(text, "hola") == 0);
    CHECK("registry.RegDeleteTreeA", RegDeleteTreeA(HKEY_CURRENT_USER, "Software\\PenguinMatrix") == ERROR_SUCCESS);
    return matrix_done();
}
