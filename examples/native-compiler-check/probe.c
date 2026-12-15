/* SPDX-License-Identifier: MIT */
#include "probe.h"

int64_t probe_sum(const int *values, size_t count) {
    int64_t sum = 0;
    for (size_t i = 0; i < count; ++i) {
        sum += values[i];
    }
    return sum;
}
