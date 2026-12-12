// system() still reaches cmd.exe for everything except the pause forms Penguin answers itself.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "check.h"

int main()
{
    CHECK("system_cmd.shell_available", system(NULL) != 0);
    // Only cmd.exe expands %OS% (to Windows_NT), so the file proves who ran the command.
    std::remove("sys_echo.txt");
    CHECK("system_cmd.echo_returns_0", system("echo SYSTEM_CMD_%OS%> sys_echo.txt") == 0);
    char line[64] = "";
    FILE *f = std::fopen("sys_echo.txt", "r");
    if (f) { if (!std::fgets(line, sizeof line, f)) line[0] = 0; std::fclose(f); }
    line[std::strcspn(line, "\r\n ")] = 0;
    CHECK("system_cmd.echo_expanded_by_cmd", std::strcmp(line, "SYSTEM_CMD_Windows_NT") == 0);
    std::remove("sys_echo.txt");
    CHECK("system_cmd.exit_code", system("exit 7") == 7);
    // A near miss is not pause: cmd.exe reports an unknown command.
    CHECK("system_cmd.pausex_not_intercepted", system("pausex") != 0);
    printf("QUIET_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.quiet_pause", system("PAUSE > nul") == 0);
    return matrix_done();
}
