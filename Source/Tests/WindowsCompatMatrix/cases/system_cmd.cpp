// system() still reaches cmd.exe for everything except the pause forms Penguin answers itself.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "check.h"

int main()
{
    // First on purpose: after other cmd children an unwrapped pause may return and hide the hang.
    printf("QUIET_WPAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.quiet_wide_pause", _wsystem(L"PAUSE > nul") == 0);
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
    // <stdlib.h> declares _wsystem as dllimport, so it is wrapped through __imp__wsystem.
    CHECK("system_cmd.wide_shell_available", _wsystem(NULL) != 0);
    CHECK("system_cmd.wide_exit_code", _wsystem(L"exit 7") == 7);
    CHECK("system_cmd.wide_pausex_not_intercepted", _wsystem(L"pausex") != 0);
    CHECK("system_cmd.wide_non_ascii", _wsystem(L"exit 0 & rem \u00f1") == 0);
    // Compound commands: cmd's own pause would hang, so every part must still run in order.
    std::remove("sys_echo.txt");
    printf("AMP_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.compound_pause", system("echo A> sys_echo.txt & @pause 1>nul & echo B>> sys_echo.txt") == 0);
    char both[2][8] = {"", ""};
    f = std::fopen("sys_echo.txt", "r");
    if (f) { for (auto &row : both) if (!std::fgets(row, sizeof row, f)) row[0] = 0; std::fclose(f); }
    std::remove("sys_echo.txt");
    CHECK("system_cmd.compound_order", both[0][0] == 'A' && both[1][0] == 'B');
    printf("AND_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.and_pause", system("echo \"x & pause\" > nul 2>&1 && pause>nul") == 0);
    CHECK("system_cmd.and_skips_pause_after_error", system("exit 5 && pause") == 5);
    CHECK("system_cmd.quoted_pause_is_text", system("echo \"& pause\" > nul") == 0);
    printf("BLOCK_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.if_block_pause", system("if 1==1 (pause>nul)") == 0);
    printf("FOR_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.for_pause", system("for %i in (1) do @pause>nul") == 0);
    f = std::fopen("sys_pause.bat", "w");
    if (f) { std::fputs("@echo off\r\necho BAT_PAUSE_NOW\r\npause>nul\r\nexit /b 6\r\n", f); std::fclose(f); }
    CHECK("system_cmd.batch_file_pause", system("sys_pause.bat") == 6);
    std::remove("sys_pause.bat");
    printf("WAMP_PAUSE_NOW\n"); fflush(stdout);
    CHECK("system_cmd.wide_compound_pause", _wsystem(L"cd . & pause > nul") == 0);
    return matrix_done();
}
