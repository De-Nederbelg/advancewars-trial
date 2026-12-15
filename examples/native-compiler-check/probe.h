/* SPDX-License-Identifier: MIT
 * Onafhankelijke C/C++ ABI-proef: enkel eigen voorbeeldcode.
 */
#ifndef PORTABLE_TOOLCHAIN_PROBE_H
#define PORTABLE_TOOLCHAIN_PROBE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

int64_t probe_sum(const int *values, size_t count);

#ifdef __cplusplus
}
#endif

#endif
