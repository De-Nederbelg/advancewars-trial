/* SPDX-License-Identifier: MIT
 * Test C++20, de C ABI, de linker en de lokale native uitvoering.
 */
#include "probe.h"

#include <array>
#include <iostream>
#include <span>

int main() {
    constexpr std::array<int, 4> values = {8, 13, 7, 14};
    const std::span<const int> input{values};
    const auto result = probe_sum(input.data(), input.size());
    if (result != 42) {
        std::cerr << "Compilerproef mislukt: " << result << '\n';
        return 1;
    }
    std::cout << "OK: C11 + C++20 gecompileerd, gelinkt en uitgevoerd.\n";
    return 0;
}
