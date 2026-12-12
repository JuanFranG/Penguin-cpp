// Helper for process_lifetime.py. Compiled with the actual IDE console object.
#include <windows.h>
#include <tlhelp32.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

int main(int argc, char** argv)
{
    const char* mode = argc > 1 ? argv[1] : "hold";
    if (!std::strcmp(mode, "alive")) {
        HANDLE process = OpenProcess(SYNCHRONIZE, FALSE, std::strtoul(argv[2], nullptr, 10));
        if (!process) return 1;
        DWORD status = WaitForSingleObject(process, 0);
        CloseHandle(process);
        return status == WAIT_TIMEOUT ? 0 : 1;
    }
    if (!std::strcmp(mode, "terminate")) {
        HANDLE process = OpenProcess(PROCESS_TERMINATE | SYNCHRONIZE, FALSE, std::strtoul(argv[2], nullptr, 10));
        if (!process) return 0;
        BOOL killed = TerminateProcess(process, 19);
        if (killed) WaitForSingleObject(process, 3000);
        CloseHandle(process);
        return killed ? 0 : 1;
    }
    if (!std::strcmp(mode, "descendants")) {
        HANDLE snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
        if (snapshot == INVALID_HANDLE_VALUE) return 2;
        std::vector<PROCESSENTRY32> entries;
        PROCESSENTRY32 entry{}; entry.dwSize = sizeof(entry);
        if (Process32First(snapshot, &entry)) do { entries.push_back(entry); } while (Process32Next(snapshot, &entry));
        CloseHandle(snapshot);
        std::vector<DWORD> parents{std::strtoul(argv[2], nullptr, 10)};
        for (size_t index = 0; index < parents.size(); ++index)
            for (const auto& e : entries)
                if (e.th32ParentProcessID == parents[index]) {
                    std::printf("DESC %lu\n", e.th32ProcessID);
                    parents.push_back(e.th32ProcessID);
                }
        return 0;
    }
    BOOL inJob = FALSE;
    if (!IsProcessInJob(GetCurrentProcess(), nullptr, &inJob)) return 3;
    std::printf("READY %lu JOB %d\n", GetCurrentProcessId(), int(inJob));
    std::fflush(stdout);
    if (!std::strcmp(mode, "hold") || !std::strcmp(mode, "leaf")) { Sleep(INFINITE); return 0; }
    char executable[32768];
    DWORD length = GetModuleFileNameA(nullptr, executable, sizeof(executable));
    if (!length || length >= sizeof(executable)) return 4;
    if (!std::strcmp(mode, "normal")) {
        std::string command = std::string("\"") + executable + "\" leaf";
        STARTUPINFOA startup{}; startup.cb = sizeof(startup);
        PROCESS_INFORMATION process{};
        if (!CreateProcessA(nullptr, &command[0], nullptr, nullptr, TRUE, 0, nullptr, nullptr, &startup, &process)) return 5;
        std::printf("SPAWN %lu\n", process.dwProcessId); std::fflush(stdout);
        CloseHandle(process.hThread); CloseHandle(process.hProcess);
        return 0; // atexit must disarm this program's job and preserve its child.
    }
    // Exercise a real cmd.exe child and grandchild, not the pause interception.
    return std::system((std::string("\"\"") + executable + "\" leaf\"").c_str());
}
