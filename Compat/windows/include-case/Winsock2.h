/* SPDX-License-Identifier: MIT
 * Windows ignores letter case in file names; Linux does not. Used only there.
 * include_next: on a case-insensitive disk a plain include would find itself. */
#pragma GCC system_header
#include_next <winsock2.h>
