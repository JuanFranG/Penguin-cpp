/* SPDX-License-Identifier: MIT
 * Copyright (c) 2026 Penguin cpp contributors
 *
 * Times the functions of a program built with -finstrument-functions: the
 * compiler calls __cyg_profile_func_enter and _exit in each of them. At the end
 * it writes <program>.penguin-profile, which Source/ProfileData.pas reads.
 *
 * - Only the processor's time counts: neither waiting for the keyboard nor for
 *   another thread. The system is asked for it only after a pause, because it
 *   is slow to answer, and now and then.
 * - Each thread has its own tables, so there are no locks.
 * - Each thread has a tree of who called whom. A function that is already in the
 *   branch goes back to its place, so recursion does not make it grow. The IDE
 *   uses it to give the time of the C++ library to the function that called it.
 * - A function's total is only added when its outermost call ends.
 */
#pragma GCC system_header
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#ifdef __x86_64__
#include <x86intrin.h>
#endif
#else
#include <dlfcn.h>
#include <limits.h>
#include <time.h>
#include <unistd.h>
#endif

#define PP_PLAIN __attribute__((no_instrument_function))
#define PP_ASK 4096
#ifdef __cplusplus
extern "C" {
#endif

typedef unsigned long long pp_time;
typedef struct { void *address; pp_time calls, total; int active; } pp_function;
typedef struct { int function, parent, child, next; pp_time self, calls; } pp_node;
typedef struct { int node, outermost; pp_time start; char *stack; } pp_frame;
typedef struct pp_thread {
    struct pp_thread *next;
    pp_function *functions; int function_count, function_room;
    pp_node *nodes; int node_count, node_room; /* the first one is the thread */
    pp_frame *frames; int depth, frame_room;
    pp_time last;   /* the clock, when the last call or return ended */
    pp_time now;    /* time of this thread: the clock without the pauses */
    pp_time cpu, cpu_now; /* what the system said the last time, and now then */
    pp_time began, waited;
    void *handle;   /* of the thread, in Windows */
    int until;      /* calls and returns until asking the system again */
} pp_thread;

static pp_thread *volatile pp_threads;
static volatile int pp_stopped;
static __thread pp_thread *pp_mine;
static pp_time pp_pause = ~(pp_time)0; /* a gap that may be a wait */
static double pp_second; /* units of the clock */

/* -------- the system -------- */
#ifdef _WIN32
static wchar_t pp_file[MAX_PATH + 32];
static int pp_whole;
static __inline PP_PLAIN pp_time pp_clock(void)
{
#ifdef __x86_64__
    return __rdtsc(); /* QueryPerformanceCounter takes 50 times longer in Wine */
#else
    LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart;
#endif
}
/* What the thread worked, in units of the clock. Windows only updates it each
 * 16 ms. Wine on macOS only knows what the whole program worked: the rest is
 * what the other threads did until their last call. */
static PP_PLAIN pp_time pp_cpu(pp_thread *t)
{
    FILETIME created, ended, kernel, user;
    pp_time result;
    pp_thread *other;
    if (pp_whole) GetProcessTimes(GetCurrentProcess(), &created, &ended, &kernel, &user);
    else GetThreadTimes(t->handle, &created, &ended, &kernel, &user);
    result = (pp_time)(((double)(((pp_time)kernel.dwHighDateTime << 32) | kernel.dwLowDateTime)
                      + (double)(((pp_time)user.dwHighDateTime << 32) | user.dwLowDateTime)) * 1e-7 * pp_second);
    if (pp_whole)
        for (other = pp_threads; other; other = other->next)
            if (other != t) result -= other->last - other->began - other->waited;
    return result;
}
static PP_PLAIN void pp_system(void)
{
    HMODULE module = NULL;
    LARGE_INTEGER frequency, from, to;
    pp_time start;
    typedef void (*pp_host)(const char **, const char **);
    pp_host host;
    const char *system = "";
    QueryPerformanceFrequency(&frequency);
    QueryPerformanceCounter(&from);
    start = pp_clock();
    do QueryPerformanceCounter(&to); while ((to.QuadPart - from.QuadPart) * 200 < frequency.QuadPart); /* 5 ms */
    pp_second = (double)(pp_clock() - start) * frequency.QuadPart / (double)(to.QuadPart - from.QuadPart);
    pp_pause = (pp_time)(pp_second * 0.06);
    host = (pp_host)(void *)GetProcAddress(GetModuleHandleA("ntdll.dll"), "wine_get_host_version");
    if (host) host(&system, NULL);
    pp_whole = !strcmp(system, "Darwin");
    GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                       (LPCWSTR)(void *)&pp_file, &module);
    if (GetModuleFileNameW(module, pp_file, MAX_PATH) >= MAX_PATH) pp_file[0] = 0;
    else wcscat(pp_file, L".penguin-profile");
}
static PP_PLAIN FILE *pp_open(void) { return pp_file[0] ? _wfopen(pp_file, L"wb") : NULL; }
#else
static char pp_file[PATH_MAX + 32];
static pid_t pp_process;
static __inline PP_PLAIN pp_time pp_clock(void)
{
    pp_time ticks;
    __asm__ __volatile__("mrs %0, cntvct_el0" : "=r"(ticks)); /* clock_gettime takes 10 times longer */
    return ticks;
}
static PP_PLAIN pp_time pp_cpu(pp_thread *t)
{
    (void)t;
    return (pp_time)((double)clock_gettime_nsec_np(CLOCK_THREAD_CPUTIME_ID) * 1e-9 * pp_second);
}
static PP_PLAIN void pp_system(void)
{
    Dl_info module;
    pp_time ticks;
    __asm__ __volatile__("mrs %0, cntfrq_el0" : "=r"(ticks));
    pp_second = (double)ticks;
    pp_pause = ticks / 5000; /* 0.2 ms */
    pp_process = getpid();
    if (dladdr((void *)&pp_file, &module) && realpath(module.dli_fname, pp_file)) strcat(pp_file, ".penguin-profile");
    else pp_file[0] = 0;
}
/* A copy made by fork() does not write over the file of the program */
static PP_PLAIN FILE *pp_open(void) { return pp_file[0] && getpid() == pp_process ? fopen(pp_file, "wb") : NULL; }
#endif

/* -------- the tables -------- */
/* One more place in a table; 0 without memory */
static PP_PLAIN int pp_room(void **table, int *room, int count, size_t size)
{
    void *larger;
    if (count < *room) return 1;
    larger = realloc(*table, (size_t)(*room ? *room * 2 : 64) * size);
    if (!larger) return 0;
    *table = larger;
    *room = *room ? *room * 2 : 64;
    return 1;
}

static PP_PLAIN pp_thread *pp_new_thread(void)
{
    pp_thread *t = (pp_thread *)calloc(1, sizeof *t);
    if (!t) return NULL;
    if (!pp_room((void **)&t->nodes, &t->node_room, 0, sizeof *t->nodes)) { free(t); return NULL; }
    memset(t->nodes, 0, sizeof *t->nodes);
    t->nodes[0].function = t->nodes[0].parent = -1;
    t->node_count = 1;
#ifdef _WIN32
    DuplicateHandle(GetCurrentProcess(), GetCurrentThread(), GetCurrentProcess(), &t->handle, 0, FALSE,
                    DUPLICATE_SAME_ACCESS);
#endif
    t->last = t->began = pp_clock();
    t->cpu = pp_cpu(t);
    do t->next = __atomic_load_n(&pp_threads, __ATOMIC_RELAXED); while (!__sync_bool_compare_and_swap(&pp_threads, t->next, t));
    pp_mine = t;
    return t;
}

/* The place of a function called from another */
static PP_PLAIN int pp_find(pp_thread *t, int from, void *address)
{
    int i, f;
    for (i = t->nodes[from].child; i; i = t->nodes[i].next)
        if (t->functions[t->nodes[i].function].address == address) return i;
    for (i = from; i; i = t->nodes[i].parent)
        if (t->functions[t->nodes[i].function].address == address) return i;
    if (!pp_room((void **)&t->nodes, &t->node_room, t->node_count, sizeof *t->nodes)) return -1;
    for (f = 0; f < t->function_count && t->functions[f].address != address; f++) {}
    if (f == t->function_count) {
        if (!pp_room((void **)&t->functions, &t->function_room, f, sizeof *t->functions)) return -1;
        memset(&t->functions[f], 0, sizeof *t->functions);
        t->functions[f].address = address;
        t->function_count++;
    }
    i = t->node_count++;
    memset(&t->nodes[i], 0, sizeof *t->nodes);
    t->nodes[i].function = f;
    t->nodes[i].parent = from;
    t->nodes[i].next = t->nodes[from].child;
    t->nodes[from].child = i;
    return i;
}

/* The time since the last call or return is of the function that was running */
static __inline PP_PLAIN void pp_advance(pp_thread *t)
{
    pp_time gap = pp_clock() - t->last;
    if (gap >= pp_pause) { /* did it work, or wait? */
        pp_time cpu = pp_cpu(t);
        long long worked = (long long)(cpu - t->cpu - (t->now - t->cpu_now));
        if (worked < 0) worked = 0;
        if ((pp_time)worked < gap) {
            t->waited += gap - worked;
            gap = worked;
        }
        t->cpu = cpu;
        t->cpu_now = t->now + gap;
        t->until = PP_ASK;
    } else if (!t->until--) { /* or measuring, which also takes time, would look like work after a wait */
        t->cpu = pp_cpu(t);
        t->cpu_now = t->now + gap;
        t->until = PP_ASK;
    }
    t->now += gap;
    t->nodes[t->depth ? t->frames[t->depth - 1].node : 0].self += gap;
}

static PP_PLAIN void pp_return(pp_thread *t)
{
    pp_frame *frame = &t->frames[--t->depth];
    pp_function *f = &t->functions[t->nodes[frame->node].function];
    f->active--;
    if (frame->outermost) f->total += t->now - frame->start;
}

PP_PLAIN int penguin_profile_write(void);
static PP_PLAIN void pp_at_exit(void) { penguin_profile_write(); }
static __attribute__((constructor)) PP_PLAIN void pp_begin(void) { pp_system(); atexit(pp_at_exit); }

PP_PLAIN void __cyg_profile_func_enter(void *function, void *caller)
{
    pp_thread *t = pp_mine;
    int node;
    (void)caller;
    if (pp_stopped || (!t && !(t = pp_new_thread()))) return;
    pp_advance(t);
    node = pp_find(t, t->depth ? t->frames[t->depth - 1].node : 0, function);
    if (node >= 0 && pp_room((void **)&t->frames, &t->frame_room, t->depth, sizeof *t->frames)) {
        pp_frame *frame = &t->frames[t->depth++];
        pp_function *f = &t->functions[t->nodes[node].function];
        t->nodes[node].calls++;
        f->calls++;
        frame->node = node;
        frame->outermost = !f->active++;
        frame->start = t->now;
        frame->stack = (char *)__builtin_frame_address(0);
    }
    t->last = pp_clock(); /* what this took is not of the program */
}

PP_PLAIN void __cyg_profile_func_exit(void *function, void *caller)
{
    pp_thread *t = pp_mine;
    int i;
    (void)caller;
    if (pp_stopped || !t) return;
    pp_advance(t);
    /* Usually the last one. With longjmp there are more, that never returned */
    for (i = t->depth - 1; i >= 0 && t->functions[t->nodes[t->frames[i].node].function].address != function; i--) {}
    if (i >= 0) while (t->depth > i) pp_return(t);
    t->last = pp_clock();
}

#ifdef __cplusplus
/* clang does not tell when an exception ends a function. The one that catches it
 * calls this: those below it in the stack are gone. */
#ifdef _WIN32
void *__real___cxa_begin_catch(void *) throw(); /* -Wl,--wrap=__cxa_begin_catch */
PP_PLAIN void *__wrap___cxa_begin_catch(void *exception) throw()
#else
PP_PLAIN void *__cxa_begin_catch(void *exception) throw()
#endif
{
    pp_thread *t = pp_mine;
    char *stack = (char *)__builtin_frame_address(0);
    if (t && !pp_stopped) {
        pp_advance(t);
        while (t->depth && t->frames[t->depth - 1].stack + 32 < stack) pp_return(t);
        t->last = pp_clock();
    }
#ifdef _WIN32
    return __real___cxa_begin_catch(exception);
#else
    typedef void *(*pp_catch)(void *);
    static pp_catch real;
    if (!real) real = (pp_catch)dlsym(RTLD_NEXT, "__cxa_begin_catch");
    return real(exception);
#endif
}
#endif

/* graphics.h also calls it, when closing the window ends the program */
PP_PLAIN int penguin_profile_write(void)
{
    FILE *file;
    pp_thread *t = pp_mine;
    int i;
    if (t && !pp_stopped) pp_advance(t);
    pp_stopped = 1;
    file = pp_open();
    if (!file) return -1;
    /* This function's address says where the system loaded the program */
    fprintf(file, "penguin-profile 1\nclock %.0f\nhere %llx\n", pp_second, (pp_time)(size_t)&penguin_profile_write);
    for (t = pp_threads; t; t = t->next) {
        fprintf(file, "thread\n");
        for (i = 0; i < t->depth; i++) /* still running */
            if (t->frames[i].outermost)
                t->functions[t->nodes[t->frames[i].node].function].total += t->now - t->frames[i].start;
        for (i = 0; i < t->function_count; i++)
            fprintf(file, "f %llx %llu %llu\n", (pp_time)(size_t)t->functions[i].address, t->functions[i].calls,
                    t->functions[i].total);
        for (i = 1; i < t->node_count; i++)
            fprintf(file, "n %d %d %llu\n", t->nodes[i].function, t->nodes[i].parent, t->nodes[i].self);
        for (i = 0; i < t->depth; i++) t->frames[i].outermost = 0;
    }
    return fclose(file);
}

#ifdef __cplusplus
}
#endif
