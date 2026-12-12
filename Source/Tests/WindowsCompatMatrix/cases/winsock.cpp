// Winsock on loopback: server thread and client in one process. Needs -lws2_32.
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <string.h>
#include "check.h"

static SOCKET listener = INVALID_SOCKET;

static DWORD WINAPI server(LPVOID)
{
    SOCKET c = accept(listener, NULL, NULL);
    if (c == INVALID_SOCKET) return 1;
    char buf[32] = "";
    int n = recv(c, buf, sizeof buf - 1, 0);
    if (n > 0) send(c, buf, n, 0);
    closesocket(c);
    return 0;
}

int main()
{
    WSADATA data;
    CHECK("winsock.WSAStartup", WSAStartup(MAKEWORD(2, 2), &data) == 0);
    listener = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    sockaddr_in addr = {};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    addr.sin_port = 0;
    CHECK("winsock.bind_listen", bind(listener, (sockaddr *)&addr, sizeof addr) == 0 && listen(listener, 1) == 0);
    int len = sizeof addr;
    getsockname(listener, (sockaddr *)&addr, &len);
    HANDLE t = CreateThread(NULL, 0, server, NULL, 0, NULL);

    SOCKET s = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    CHECK("winsock.connect", connect(s, (sockaddr *)&addr, sizeof addr) == 0);
    send(s, "ping", 4, 0);
    char buf[32] = "";
    int n = recv(s, buf, sizeof buf - 1, 0);
    CHECK("winsock.echo", n == 4 && strcmp(buf, "ping") == 0);
    closesocket(s);
    WaitForSingleObject(t, 5000); CloseHandle(t);
    closesocket(listener);

    char ip[INET_ADDRSTRLEN] = "";
    CHECK("winsock.inet_ntop", inet_ntop(AF_INET, &addr.sin_addr, ip, sizeof ip) && strcmp(ip, "127.0.0.1") == 0);
    addrinfo *info = NULL;
    CHECK("winsock.getaddrinfo_localhost", getaddrinfo("localhost", "80", NULL, &info) == 0);
    if (info) freeaddrinfo(info);
    CHECK("winsock.WSACleanup", WSACleanup() == 0);
    return matrix_done();
}
