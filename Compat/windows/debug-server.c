/* SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Penguin cpp contributors. See Compat/windows/LICENSE.
 *
 * Lets LLDB debug a Windows program from outside Wine. winedbg cannot do it
 * for x64 programs on Apple Silicon, so the program answers LLDB itself: this
 * file, linked only into builds with debug information, speaks the GDB remote
 * protocol on a loopback port. It does nothing unless the IDE sets
 * PENGUIN_DEBUG_PORT:
 *   "port"      F5: waits for LLDB before main.
 *   "port:key"  F10 and F11: runs as always, and "Attach to process" can stop it
 *               later. The IDE sends the key first; LLDB may connect after it.
 *               Without the key any local program or web page could take control.
 *
 * One extra thread serves the socket. Breakpoints, steps and crashes arrive
 * at a vectored exception handler, which parks the thread while LLDB looks.
 * Every other thread is suspended meanwhile, and may hold the heap or C
 * library locks: the server therefore uses neither, only static buffers and
 * system calls.
 */
#include <winsock2.h>
#include <windows.h>
#include <stddef.h>
#include <stdlib.h>

#define DBG_THREADS 256
#define DBG_BREAKS 256
#define DBG_PACKET 16384
#define DBG_TRAP 0x100 /* EFLAGS.TF: stop after one instruction */

typedef struct {
    DWORD id;
    HANDLE handle;
    CONTEXT *context;   /* where its registers are while stopped */
    CONTEXT own;        /* copy, for threads stopped by SuspendThread */
    int parked;         /* waits inside the exception handler */
    int suspended, stepping;
    int outside;        /* stopped in a DLL: own is the frame of the program that called it */
} dbg_thread;

static struct {
    SOCKET client;
    DWORD server_id;
    HANDLE stopped, resume;
    volatile LONG owner;        /* thread that reports a stop, 0 none */
    CONTEXT *volatile context;
    volatile int signal, breakpoint;
    int running, no_ack, connected;
    int first;                  /* the first stop answers "?", unasked for */
    char key[33];               /* of a program that runs without waiting; empty with F5 */
    BYTE *back;                 /* where a DLL returns to the program, for a step out of it */
    ULONG_PTR image, image_end;
    DWORD current;
    dbg_thread threads[DBG_THREADS];
    int thread_count;
    struct { BYTE *at; BYTE old; } breaks[DBG_BREAKS];
    int break_count;
    char in[DBG_PACKET], out[DBG_PACKET];
    int out_length;
    char raw[4096];
    int raw_length, raw_at;
} dbg;

/* ---- Small helpers instead of the C library ---- */

static int dbg_hex(char c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}
static ULONG64 dbg_number(const char **s)
{
    ULONG64 value = 0;
    while (dbg_hex(**s) >= 0) value = value << 4 | (ULONG64)dbg_hex(*(*s)++);
    return value;
}
static int dbg_starts(const char *s, const char *with)
{
    while (*with) if (*s++ != *with++) return 0;
    return 1;
}
static void dbg_char(char c) { if (dbg.out_length < DBG_PACKET - 8) dbg.out[dbg.out_length++] = c; }
static void dbg_text(const char *s) { while (*s) dbg_char(*s++); }
static void dbg_byte(BYTE b) { static const char d[] = "0123456789abcdef"; dbg_char(d[b >> 4]); dbg_char(d[b & 15]); }
static void dbg_bytes(const void *data, int count) { int i; for (i = 0; i < count; i++) dbg_byte(((const BYTE *)data)[i]); }
static void dbg_hexnumber(ULONG64 value)
{
    int shift = 60;
    while (shift && !(value >> shift & 15)) shift -= 4;
    for (; shift >= 0; shift -= 4) dbg_char("0123456789abcdef"[value >> shift & 15]);
}
static void dbg_decimal(unsigned value) { if (value >= 10) dbg_decimal(value / 10); dbg_char((char)('0' + value % 10)); }

/* ---- Socket ---- */

static int dbg_send(const char *data, int length)
{
    while (length > 0) {
        int sent = send(dbg.client, data, length, 0);
        if (sent <= 0) return 0;
        data += sent; length -= sent;
    }
    return 1;
}
static void dbg_reply(void)
{
    static const char digits[] = "0123456789abcdef";
    static char frame[DBG_PACKET + 4];
    BYTE sum = 0;
    int i, n = 0;
    frame[n++] = '$';
    for (i = 0; i < dbg.out_length; i++) { frame[n++] = dbg.out[i]; sum = (BYTE)(sum + dbg.out[i]); }
    frame[n++] = '#'; frame[n++] = digits[sum >> 4]; frame[n++] = digits[sum & 15];
    dbg_send(frame, n);
    dbg.out_length = 0;
}
/* Next byte, or -1 when the debugger has gone. */
static int dbg_get(void)
{
    if (dbg.raw_at == dbg.raw_length) {
        dbg.raw_at = 0;
        dbg.raw_length = recv(dbg.client, dbg.raw, sizeof(dbg.raw), 0);
        if (dbg.raw_length <= 0) { dbg.raw_length = 0; return -1; }
    }
    return (unsigned char)dbg.raw[dbg.raw_at++];
}
static int dbg_pending(void)
{
    fd_set set;
    struct timeval now = {0, 0};
    if (dbg.raw_at < dbg.raw_length) return 1;
    FD_ZERO(&set); FD_SET(dbg.client, &set);
    return select(0, &set, NULL, NULL, &now) > 0;
}
/* Reads one packet into dbg.in: its length, or -1 when the debugger has gone. */
static int dbg_packet(void)
{
    for (;;) {
        int c, n = 0;
        do { if ((c = dbg_get()) < 0) return -1; } while (c != '$');
        while ((c = dbg_get()) >= 0 && c != '#') if (n < DBG_PACKET - 1) dbg.in[n++] = (char)c;
        if (c < 0 || dbg_get() < 0 || dbg_get() < 0) return -1; /* checksum: loopback TCP is reliable */
        dbg.in[n] = 0;
        if (!dbg.no_ack) dbg_send("+", 1);
        return n;
    }
}

/* ---- Memory and breakpoints ---- */

static int dbg_write(BYTE *at, const BYTE *data, SIZE_T count)
{
    SIZE_T done = 0;
    DWORD old, unused;
    if (!VirtualProtect(at, count, PAGE_EXECUTE_READWRITE, &old)) return 0;
    WriteProcessMemory(GetCurrentProcess(), at, data, count, &done);
    VirtualProtect(at, count, old, &unused);
    FlushInstructionCache(GetCurrentProcess(), at, count);
    return done == count;
}
static int dbg_find_break(const BYTE *at)
{
    int i;
    for (i = 0; i < dbg.break_count; i++) if (dbg.breaks[i].at == at) return i;
    return -1;
}
static int dbg_set_break(BYTE *at)
{
    static const BYTE trap = 0xCC;
    SIZE_T done;
    if (dbg_find_break(at) >= 0) return 1;
    if (dbg.break_count == DBG_BREAKS ||
        !ReadProcessMemory(GetCurrentProcess(), at, &dbg.breaks[dbg.break_count].old, 1, &done) || done != 1) return 0;
    dbg.breaks[dbg.break_count].at = at;
    if (!dbg_write(at, &trap, 1)) return 0;
    dbg.break_count++;
    return 1;
}
static int dbg_clear_break(int i)
{
    if (i < 0) return 0;
    dbg_write(dbg.breaks[i].at, &dbg.breaks[i].old, 1);
    dbg.breaks[i] = dbg.breaks[--dbg.break_count];
    return 1;
}
/* Memory as the program wrote it: without our breakpoints. */
static SIZE_T dbg_read(BYTE *at, BYTE *into, SIZE_T count)
{
    SIZE_T done = 0;
    int i;
    if (!ReadProcessMemory(GetCurrentProcess(), at, into, count, &done) && !done && count > 1) {
        /* The range may end in an unmapped page. */
        SIZE_T first = 4096 - ((ULONG_PTR)at & 4095);
        if (first >= count || !ReadProcessMemory(GetCurrentProcess(), at, into, first, &done)) return 0;
    }
    for (i = 0; i < dbg.break_count; i++)
        if (dbg.breaks[i].at >= at && dbg.breaks[i].at < at + done) into[dbg.breaks[i].at - at] = dbg.breaks[i].old;
    return done;
}

/* ---- Registers, in the order qRegisterInfo gives them ---- */

static const struct { const char *name, *generic; short dwarf, size, offset; } dbg_registers[] = {
#define DBG_REG(name, generic, dwarf, field) {name, generic, dwarf, 8, (short)offsetof(CONTEXT, field)}
    DBG_REG("rax", "", 0, Rax), DBG_REG("rbx", "", 3, Rbx), DBG_REG("rcx", "arg1", 2, Rcx), DBG_REG("rdx", "arg2", 1, Rdx),
    DBG_REG("rsi", "", 4, Rsi), DBG_REG("rdi", "", 5, Rdi), DBG_REG("rbp", "fp", 6, Rbp), DBG_REG("rsp", "sp", 7, Rsp),
    DBG_REG("r8", "arg3", 8, R8), DBG_REG("r9", "arg4", 9, R9), DBG_REG("r10", "", 10, R10), DBG_REG("r11", "", 11, R11),
    DBG_REG("r12", "", 12, R12), DBG_REG("r13", "", 13, R13), DBG_REG("r14", "", 14, R14), DBG_REG("r15", "", 15, R15),
    DBG_REG("rip", "pc", 16, Rip), {"rflags", "flags", 49, 4, (short)offsetof(CONTEXT, EFlags)},
#define DBG_XMM(name, n) {name, "", 17 + n, 16, (short)(offsetof(CONTEXT, Xmm0) + 16 * n)}
    DBG_XMM("xmm0", 0), DBG_XMM("xmm1", 1), DBG_XMM("xmm2", 2), DBG_XMM("xmm3", 3), DBG_XMM("xmm4", 4), DBG_XMM("xmm5", 5),
    DBG_XMM("xmm6", 6), DBG_XMM("xmm7", 7), DBG_XMM("xmm8", 8), DBG_XMM("xmm9", 9), DBG_XMM("xmm10", 10), DBG_XMM("xmm11", 11),
    DBG_XMM("xmm12", 12), DBG_XMM("xmm13", 13), DBG_XMM("xmm14", 14), DBG_XMM("xmm15", 15)
};
#define DBG_REGISTERS ((int)(sizeof(dbg_registers) / sizeof(dbg_registers[0])))

static void dbg_register_info(int i)
{
    int j, offset = 0;
    if (i < 0 || i >= DBG_REGISTERS) { dbg_text("E45"); return; }
    for (j = 0; j < i; j++) offset += dbg_registers[j].size;
    dbg_text("name:"); dbg_text(dbg_registers[i].name);
    dbg_text(";bitsize:"); dbg_decimal((unsigned)dbg_registers[i].size * 8);
    dbg_text(";offset:"); dbg_decimal((unsigned)offset);
    dbg_text(dbg_registers[i].size == 16 ? ";encoding:vector;format:vector-uint8;set:Floating Point Registers"
                                         : ";encoding:uint;format:hex;set:General Purpose Registers");
    dbg_text(";ehframe:"); dbg_decimal((unsigned)dbg_registers[i].dwarf);
    dbg_text(";dwarf:"); dbg_decimal((unsigned)dbg_registers[i].dwarf);
    if (*dbg_registers[i].generic) { dbg_text(";generic:"); dbg_text(dbg_registers[i].generic); }
    dbg_char(';');
}

/* ---- Threads ---- */

static dbg_thread *dbg_thread_of(DWORD id)
{
    int i;
    for (i = 0; i < dbg.thread_count; i++) if (dbg.threads[i].id == id) return &dbg.threads[i];
    return NULL;
}
/* NtGetNextThread needs no heap, unlike the toolhelp snapshot. */
static LONG(NTAPI *dbg_next_thread)(HANDLE, HANDLE, ACCESS_MASK, ULONG, ULONG, HANDLE *);

static void dbg_suspend_others(void)
{
    static DWORD held[DBG_THREADS]; /* still suspended since a one-thread step: once is enough */
    HANDLE previous = NULL, next;
    int i, held_count = 0, count = 0;
    for (i = 0; i < dbg.thread_count; i++) {
        if (dbg.threads[i].suspended) held[held_count++] = dbg.threads[i].id;
        CloseHandle(dbg.threads[i].handle);
    }
    dbg.thread_count = 0;
    while (dbg_next_thread && count < DBG_THREADS &&
           dbg_next_thread(GetCurrentProcess(), previous, THREAD_ALL_ACCESS, 0, 0, &next) >= 0) {
        DWORD id = GetThreadId(next);
        if (previous && (!count || dbg.threads[count - 1].handle != previous)) CloseHandle(previous);
        previous = next;
        if (!id || id == dbg.server_id || WaitForSingleObject(next, 0) == WAIT_OBJECT_0) continue;
        dbg.threads[count].id = id;
        dbg.threads[count].handle = next;
        dbg.threads[count].context = NULL;
        dbg.threads[count].stepping = 0;
        dbg.threads[count].outside = 0;
        dbg.threads[count].parked = id == (DWORD)dbg.owner;
        if (dbg.threads[count].parked) dbg.threads[count].context = dbg.context;
        for (i = 0; i < held_count && held[i] != id; i++) {}
        dbg.threads[count].suspended = !dbg.threads[count].parked && (i < held_count || SuspendThread(next) != (DWORD)-1);
        count++;
    }
    if (previous && (!count || dbg.threads[count - 1].handle != previous)) CloseHandle(previous);
    dbg.thread_count = count;
}
/* LLDB only knows the program. For a thread waiting inside Windows (the
 * keyboard, Sleep, a window) give it the call that the program made. */
static void dbg_leave_dll(dbg_thread *thread)
{
    static CONTEXT frame;
    int i;
    frame = thread->own;
    for (i = 0; i < 64 && frame.Rip; i++) {
        ULONG64 base, established;
        void *data;
        RUNTIME_FUNCTION *function;
        if (frame.Rip >= dbg.image && frame.Rip < dbg.image_end) {
            thread->own = frame;
            thread->outside = i > 0;
            if (i) thread->own.Rip--; /* in the call: where it returns may be the next line */
            return;
        }
        function = RtlLookupFunctionEntry(frame.Rip, &base, NULL);
        if (function) RtlVirtualUnwind(UNW_FLAG_NHANDLER, base, frame.Rip, function, &frame, &data, &established, NULL);
        else {
            SIZE_T done;
            if (!ReadProcessMemory(GetCurrentProcess(), (void *)(ULONG_PTR)frame.Rsp, &frame.Rip, 8, &done)) return;
            frame.Rsp += 8;
        }
    }
}
static CONTEXT *dbg_context(dbg_thread *thread)
{
    if (!thread) return NULL;
    if (!thread->context) {
        thread->own.ContextFlags = CONTEXT_FULL | CONTEXT_FLOATING_POINT;
        if (!GetThreadContext(thread->handle, &thread->own)) return NULL;
        dbg_leave_dll(thread);
        thread->context = &thread->own;
    }
    return thread->context;
}

static LONG CALLBACK dbg_exception(EXCEPTION_POINTERS *info)
{
    DWORD id = GetCurrentThreadId();
    DWORD code = info->ExceptionRecord->ExceptionCode;
    int signal, breakpoint = 0;
    if (!dbg.connected || id == dbg.server_id) return EXCEPTION_CONTINUE_SEARCH;
    switch (code) {
    case EXCEPTION_BREAKPOINT: signal = 5; breakpoint = 1; break;
    case EXCEPTION_SINGLE_STEP: signal = 5; break;
    case EXCEPTION_ACCESS_VIOLATION: case EXCEPTION_STACK_OVERFLOW: case EXCEPTION_IN_PAGE_ERROR: signal = 11; break;
    case EXCEPTION_INT_DIVIDE_BY_ZERO: case EXCEPTION_INT_OVERFLOW: case EXCEPTION_FLT_DIVIDE_BY_ZERO:
    case EXCEPTION_FLT_INVALID_OPERATION: signal = 8; break;
    case EXCEPTION_ILLEGAL_INSTRUCTION: case EXCEPTION_PRIV_INSTRUCTION: signal = 4; break;
    case EXCEPTION_DATATYPE_MISALIGNMENT: signal = 10; break;
    default: return EXCEPTION_CONTINUE_SEARCH; /* C++ exceptions, debug strings... */
    }
    /* One stop at a time; another thread waits here until the first resumes. */
    while (InterlockedCompareExchange(&dbg.owner, (LONG)id, 0)) Sleep(1);
    if (breakpoint) {
        BYTE *at = (BYTE *)info->ExceptionRecord->ExceptionAddress;
        /* Reached just as the debugger removed it: run the real instruction. */
        if (dbg_find_break(at) < 0 && *at != 0xCC) {
            info->ContextRecord->Rip = (DWORD64)at;
            InterlockedExchange(&dbg.owner, 0);
            return EXCEPTION_CONTINUE_EXECUTION;
        }
        info->ContextRecord->Rip = (DWORD64)at;
        if (dbg_find_break(at) < 0) info->ContextRecord->Rip++; /* the program's own int3 */
    }
    info->ContextRecord->EFlags &= ~(DWORD)DBG_TRAP;
    dbg.context = info->ContextRecord;
    dbg.signal = signal;
    dbg.breakpoint = breakpoint;
    ResetEvent(dbg.resume);
    SetEvent(dbg.stopped);
    WaitForSingleObject(dbg.resume, INFINITE);
    dbg.context = NULL;
    InterlockedExchange(&dbg.owner, 0);
    /* A crash continues into the program's own handling, which usually ends it. */
    return signal == 5 ? EXCEPTION_CONTINUE_EXECUTION : EXCEPTION_CONTINUE_SEARCH;
}

static void dbg_stop_reply(void)
{
    dbg_thread *thread = dbg_thread_of(dbg.current);
    CONTEXT *context = dbg_context(thread);
    int i;
    dbg_char('T'); dbg_byte((BYTE)dbg.signal);
    dbg_text("thread:"); dbg_hexnumber(dbg.current); dbg_char(';');
    dbg_text("threads:");
    for (i = 0; i < dbg.thread_count; i++) { if (i) dbg_char(','); dbg_hexnumber(dbg.threads[i].id); }
    dbg_char(';');
    if (dbg.signal == 5) dbg_text(dbg.breakpoint ? "reason:breakpoint;" : "reason:trace;");
    if (context) { dbg_text("10:"); dbg_bytes(&context->Rip, 8); dbg_char(';'); }
}
/* step: that thread runs one instruction; only: the others stay suspended. */
static void dbg_resume(DWORD step, int only)
{
    int i;
    for (i = 0; i < dbg.thread_count; i++) {
        dbg_thread *thread = &dbg.threads[i];
        CONTEXT *context = thread->context;
        if (thread->id == step) {
            context = dbg_context(thread);
            if (context && thread->outside) { /* its step ends when Windows returns */
                BYTE *at = (BYTE *)(ULONG_PTR)context->Rip + 1;
                if (dbg_find_break(at) < 0 && dbg_set_break(at)) dbg.back = at;
                only = 0; /* it may be waiting for another thread */
            } else if (context) context->EFlags |= DBG_TRAP;
        }
        if (context && !thread->parked && !thread->outside) {
            context->ContextFlags = CONTEXT_FULL | CONTEXT_FLOATING_POINT;
            SetThreadContext(thread->handle, context);
        }
        thread->context = NULL;
    }
    dbg.running = 1;
    for (i = 0; i < dbg.thread_count; i++)
        if (dbg.threads[i].suspended && (!only || dbg.threads[i].id == step)) {
            ResumeThread(dbg.threads[i].handle);
            dbg.threads[i].suspended = 0;
        }
    for (i = 0; i < dbg.thread_count; i++)
        if (dbg.threads[i].parked && (!only || dbg.threads[i].id == step)) SetEvent(dbg.resume);
}
/* After any stop */
static void dbg_forget_back(void)
{
    if (!dbg.back) return;
    if (dbg.context && dbg.context->Rip == (ULONG_PTR)dbg.back) dbg.breakpoint = 0; /* the end of a step */
    dbg_clear_break(dbg_find_break(dbg.back));
    dbg.back = NULL;
}
/* Stops the threads where they are. 0: one of them stopped by itself meanwhile */
static int dbg_pause(void)
{
    int i;
    dbg.running = 0;
    dbg.signal = 2;
    dbg.breakpoint = 0;
    dbg_suspend_others();
    if (dbg.owner) {
        for (i = 0; i < dbg.thread_count; i++) if (dbg.threads[i].suspended) ResumeThread(dbg.threads[i].handle);
        dbg.running = 1;
        return 0;
    }
    dbg_forget_back();
    if (!dbg_thread_of(dbg.current) && dbg.thread_count) dbg.current = dbg.threads[0].id;
    return 1;
}
static void dbg_detach(void)
{
    int i;
    while (dbg.break_count) dbg_clear_break(dbg.break_count - 1);
    dbg.connected = 0;
    if (!dbg.running) dbg_resume(0, 0);
    for (i = 0; i < dbg.thread_count; i++) if (dbg.threads[i].suspended) ResumeThread(dbg.threads[i].handle);
    closesocket(dbg.client);
}

/* ---- Packets ---- */

static dbg_thread *dbg_packet_thread(const char *s)
{
    while (*s && !dbg_starts(s, "thread:")) s++;
    if (*s) { s += 7; return dbg_thread_of((DWORD)dbg_number(&s)); }
    return dbg_thread_of(dbg.current);
}
/* 0: the server must end. */
static int dbg_command(void)
{
    const char *s = dbg.in + 1;
    static BYTE data[DBG_PACKET / 2];
    int i;
    switch (dbg.in[0]) {
    case '?': dbg_stop_reply(); break;
    case 'q':
        if (dbg_starts(s, "Supported")) dbg_text("PacketSize=2000;QStartNoAckMode+;vContSupported+");
        else if (dbg_starts(s, "HostInfo")) {
            dbg_text("triple:"); dbg_bytes("x86_64-w64-windows-gnu", 22);
            dbg_text(";ptrsize:8;endian:little;watchpoint_exceptions_received:after;");
        } else if (dbg_starts(s, "ProcessInfo") && s[11] != 'P') {
            dbg_text("pid:"); dbg_hexnumber(GetCurrentProcessId());
            dbg_text(";triple:"); dbg_bytes("x86_64-w64-windows-gnu", 22); dbg_text(";ostype:windows;endian:little;ptrsize:8;");
        } else if (dbg_starts(s, "RegisterInfo")) { s += 12; dbg_register_info((int)dbg_number(&s)); }
        else if (dbg_starts(s, "FileLoadAddress:")) dbg_hexnumber((ULONG_PTR)GetModuleHandleA(NULL)); /* only the program has symbols */
        else if (dbg_starts(s, "fThreadInfo")) {
            dbg_char('m');
            for (i = 0; i < dbg.thread_count; i++) { if (i) dbg_char(','); dbg_hexnumber(dbg.threads[i].id); }
        } else if (dbg_starts(s, "sThreadInfo")) dbg_char('l');
        else if (*s == 'C' && !s[1]) { dbg_text("QC"); dbg_hexnumber(dbg.current); }
        else if (dbg_starts(s, "MemoryRegionInfo:")) {
            MEMORY_BASIC_INFORMATION region;
            BYTE *at;
            s += 17; at = (BYTE *)(ULONG_PTR)dbg_number(&s);
            if (!VirtualQuery(at, &region, sizeof(region))) { dbg_text("E01"); break; }
            dbg_text("start:"); dbg_hexnumber((ULONG_PTR)region.BaseAddress);
            dbg_text(";size:"); dbg_hexnumber(region.RegionSize); dbg_char(';');
            if (region.State == MEM_COMMIT && !(region.Protect & (PAGE_NOACCESS | PAGE_GUARD))) {
                dbg_text("permissions:r");
                if (region.Protect & (PAGE_READWRITE | PAGE_WRITECOPY | PAGE_EXECUTE_READWRITE | PAGE_EXECUTE_WRITECOPY)) dbg_char('w');
                if (region.Protect & (PAGE_EXECUTE | PAGE_EXECUTE_READ | PAGE_EXECUTE_READWRITE | PAGE_EXECUTE_WRITECOPY)) dbg_char('x');
                dbg_char(';');
            }
        }
        break; /* anything else: empty, "not supported" */
    case 'Q':
        if (dbg_starts(s, "StartNoAckMode")) { dbg_text("OK"); dbg_reply(); dbg.no_ack = 1; return 1; }
        if (dbg_starts(s, "ThreadSuffixSupported")) dbg_text("OK");
        break;
    case 'H':
        if (*s == 'g' && dbg_hex(s[1]) >= 0) {
            s++; i = (int)dbg_number(&s);
            if (dbg_thread_of((DWORD)i)) dbg.current = (DWORD)i;
        }
        dbg_text("OK");
        break;
    case 'T': dbg_text(dbg_thread_of((DWORD)dbg_number(&s)) ? "OK" : "E01"); break;
    case 'p': case 'P': case 'g': case 'G': {
        dbg_thread *thread = dbg_packet_thread(s);
        CONTEXT *context = dbg_context(thread);
        if (!context || (thread->outside && (dbg.in[0] == 'P' || dbg.in[0] == 'G'))) { dbg_text("E01"); break; }
        if (dbg.in[0] == 'g') {
            for (i = 0; i < DBG_REGISTERS; i++) dbg_bytes((BYTE *)context + dbg_registers[i].offset, dbg_registers[i].size);
            break;
        }
        if (dbg.in[0] == 'G') {
            int j;
            for (i = 0; i < DBG_REGISTERS; i++)
                for (j = 0; j < dbg_registers[i].size && dbg_hex(s[0]) >= 0 && dbg_hex(s[1]) >= 0; j++, s += 2)
                    ((BYTE *)context)[dbg_registers[i].offset + j] = (BYTE)(dbg_hex(s[0]) << 4 | dbg_hex(s[1]));
            dbg_text("OK");
            break;
        }
        i = (int)dbg_number(&s);
        if (i >= DBG_REGISTERS) { dbg_text("E45"); break; }
        if (dbg.in[0] == 'p') dbg_bytes((BYTE *)context + dbg_registers[i].offset, dbg_registers[i].size);
        else {
            BYTE *to = (BYTE *)context + dbg_registers[i].offset, *end = to + dbg_registers[i].size;
            if (*s == '=') s++;
            for (; to < end && dbg_hex(s[0]) >= 0 && dbg_hex(s[1]) >= 0; s += 2) *to++ = (BYTE)(dbg_hex(s[0]) << 4 | dbg_hex(s[1]));
            dbg_text("OK");
        }
        break;
    }
    case 'm': {
        BYTE *at = (BYTE *)(ULONG_PTR)dbg_number(&s);
        SIZE_T count = *s == ',' ? (s++, (SIZE_T)dbg_number(&s)) : 0;
        if (count > (DBG_PACKET - 16) / 2) count = (DBG_PACKET - 16) / 2;
        count = dbg_read(at, data, count);
        if (count) dbg_bytes(data, (int)count); else dbg_text("E08");
        break;
    }
    case 'M': {
        BYTE *at = (BYTE *)(ULONG_PTR)dbg_number(&s);
        SIZE_T count = *s == ',' ? (s++, (SIZE_T)dbg_number(&s)) : 0, n = 0;
        if (*s == ':') s++;
        for (; n < count && n < sizeof(data) && dbg_hex(s[0]) >= 0 && dbg_hex(s[1]) >= 0; s += 2)
            data[n++] = (BYTE)(dbg_hex(s[0]) << 4 | dbg_hex(s[1]));
        dbg_text(n == count && dbg_write(at, data, n) ? "OK" : "E08");
        break;
    }
    case 'Z': case 'z':
        if (*s != '0') break; /* software breakpoints only */
        s += 2;
        {
            BYTE *at = (BYTE *)(ULONG_PTR)dbg_number(&s);
            dbg_text((dbg.in[0] == 'Z' ? dbg_set_break(at) : dbg_clear_break(dbg_find_break(at))) ? "OK" : "E08");
        }
        break;
    case 'v':
        if (dbg_starts(s, "Cont?")) { dbg_text("vCont;c;C;s;S"); break; }
        if (dbg_starts(s, "Cont")) {
            /* ";s:1a4;c" steps one thread and runs the rest. */
            DWORD step = 0;
            int others = 0;
            for (s += 4; *s == ';';) {
                char action = *++s;
                DWORD id = 0;
                s++;
                if (action == 'C' || action == 'S') dbg_number(&s);
                if (*s == ':') { s++; id = (DWORD)dbg_number(&s); }
                if ((action == 's' || action == 'S') && !step) step = id ? id : dbg.current;
                else others = 1;
                while (*s && *s != ';') s++;
            }
            dbg_resume(step, step && !others);
            return 1;
        }
        break;
    case 'c': case 'C': dbg_resume(0, 0); return 1;
    case 's': case 'S': dbg_resume(dbg.current, 1); return 1;
    case 'D': dbg_text("OK"); dbg_reply(); dbg_detach(); return 0;
    case 'k': TerminateProcess(GetCurrentProcess(), 1); return 0;
    }
    dbg_reply();
    return 1;
}

/* Waits for LLDB, and for the key before it. 0: the server must end. */
static int dbg_accept(SOCKET server)
{
    ULONGLONG allowed = 0; /* when the key came */
    for (;;) {
        DWORD patience = 2000;
        dbg.client = accept(server, NULL, NULL);
        if (dbg.client == INVALID_SOCKET) return 0;
        if (dbg.key[0]) setsockopt(dbg.client, SOL_SOCKET, SO_RCVTIMEO, (const char *)&patience, sizeof(patience));
        dbg.raw_at = dbg.raw_length = 0;
        if (dbg.key[0] && (!allowed || GetTickCount64() - allowed > 15000)) {
            int i = 0;
            while (i < 32 && dbg_get() == (unsigned char)dbg.key[i]) i++;
            allowed = i == 32 ? GetTickCount64() : 0;
            if (allowed) dbg_send("OK", 2);
        } else {
            /* With F5 the IDE only checks that somebody listens, then LLDB connects. */
            dbg.raw_length = recv(dbg.client, dbg.raw, sizeof(dbg.raw), 0);
            if (dbg.raw_length > 0) {
                BOOL yes = TRUE;
                patience = 0;
                setsockopt(dbg.client, SOL_SOCKET, SO_RCVTIMEO, (const char *)&patience, sizeof(patience));
                setsockopt(dbg.client, IPPROTO_TCP, TCP_NODELAY, (const char *)&yes, sizeof(yes));
                return 1;
            }
        }
        closesocket(dbg.client);
    }
}

static void dbg_session(void)
{
    dbg.no_ack = 0;
    dbg.first = 1;
    dbg.running = 1;
    dbg.connected = 1;
    for (;;) {
        if (dbg.running) {
            if (WaitForSingleObject(dbg.stopped, dbg.first && dbg.key[0] ? 0 : 10) == WAIT_OBJECT_0) {
                dbg.running = 0;
                dbg.current = (DWORD)dbg.owner;
                dbg_suspend_others();
                dbg_forget_back();
                if (dbg.first) dbg.first = 0;
                else { dbg_stop_reply(); dbg_reply(); }
            } else if (dbg.first) { /* not stopped yet: answer later */
                if (dbg.key[0]) dbg.first = !dbg_pause();
            } else if (dbg_pending()) {
                int c = dbg_get();
                if (c < 0) { dbg_detach(); return; }
                if (c == 3 && !dbg.owner && dbg_pause()) { dbg_stop_reply(); dbg_reply(); }
            }
        } else if (dbg_packet() < 0) { dbg_detach(); return; }
        else if (!dbg_command()) return;
    }
}

static DWORD WINAPI dbg_serve(LPVOID listener)
{
    SOCKET server = (SOCKET)(ULONG_PTR)listener;
    dbg.server_id = GetCurrentThreadId();
    while (dbg_accept(server)) {
        if (!dbg.key[0]) closesocket(server);
        dbg_session();
        if (!dbg.key[0]) break; /* the others can be attached to again */
    }
    return 0;
}

/* Runs after the program's own atexit functions and destructors. */
static int dbg_status;
static void dbg_exited(void)
{
    if (!dbg.connected) return;
    dbg.connected = 0; /* the server thread only waits: this thread is running */
    dbg.out_length = 0;
    dbg_char('W'); dbg_byte((BYTE)dbg_status);
    dbg_reply();
    shutdown(dbg.client, SD_SEND);
}
/* A crash the program did not handle, already shown at its line: end here
 * instead of letting Wine open its own debugger. */
static LONG WINAPI dbg_unhandled(EXCEPTION_POINTERS *info)
{
    if (!dbg.connected) return EXCEPTION_CONTINUE_SEARCH;
    dbg.connected = 0;
    dbg.out_length = 0;
    dbg_char('X'); dbg_byte((BYTE)dbg.signal);
    dbg_reply();
    TerminateProcess(GetCurrentProcess(), info->ExceptionRecord->ExceptionCode);
    return EXCEPTION_EXECUTE_HANDLER;
}

#ifdef __cplusplus
extern "C" {
#endif
__attribute__((noreturn)) void __real_exit(int code);
__attribute__((noreturn)) void __wrap_exit(int code);
#ifdef __cplusplus
}
#endif
/* atexit functions are not told the exit code: remember it (-Wl,--wrap=exit). */
void __wrap_exit(int code) { dbg_status = code; __real_exit(code); }

static void __attribute__((constructor(102))) dbg_start(void)
{
    char text[48];
    const char *s = text;
    int i;
    unsigned port = 0;
    WSADATA data;
    SOCKET server;
    struct sockaddr_in address;
    HANDLE thread;
    if (!GetEnvironmentVariableA("PENGUIN_DEBUG_PORT", text, sizeof(text))) return;
    SetEnvironmentVariableA("PENGUIN_DEBUG_PORT", NULL); /* child programs are not debugged */
    while (*s >= '0' && *s <= '9') port = port * 10 + (unsigned)(*s++ - '0');
    if (*s == ':') for (i = 0, s++; i < 32 && *s; i++) dbg.key[i] = *s++;
    if (!port || port > 65535 || (dbg.key[0] && !dbg.key[31]) || WSAStartup(MAKEWORD(2, 2), &data)) return;
    server = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    ZeroMemory(&address, sizeof(address));
    address.sin_family = AF_INET;
    address.sin_port = htons((u_short)port);
    address.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    if (server == INVALID_SOCKET || bind(server, (struct sockaddr *)&address, sizeof(address)) || listen(server, 4)) return;
    SetHandleInformation((HANDLE)server, HANDLE_FLAG_INHERIT, 0); /* child programs would keep the port */
    dbg.image = (ULONG_PTR)GetModuleHandleA(NULL);
    dbg.image_end = dbg.image + ((IMAGE_NT_HEADERS *)(dbg.image + ((IMAGE_DOS_HEADER *)dbg.image)->e_lfanew))->OptionalHeader.SizeOfImage;
    *(FARPROC *)&dbg_next_thread = GetProcAddress(GetModuleHandleA("ntdll.dll"), "NtGetNextThread");
    dbg.stopped = CreateEventA(NULL, FALSE, FALSE, NULL);
    dbg.resume = CreateEventA(NULL, FALSE, FALSE, NULL);
    AddVectoredExceptionHandler(1, dbg_exception);
    SetUnhandledExceptionFilter(dbg_unhandled);
    atexit(dbg_exited);
    thread = CreateThread(NULL, 0, dbg_serve, (LPVOID)(ULONG_PTR)server, 0, NULL);
    if (!thread) return;
    CloseHandle(thread);
    if (dbg.key[0]) return;
    /* Wait here for LLDB: it sets its breakpoints before main. */
    while (!dbg.connected) Sleep(5);
    __asm__ volatile("int3");
}
