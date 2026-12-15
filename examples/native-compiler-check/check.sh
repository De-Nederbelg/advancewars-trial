#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Losstaande ontwikkelcompilerproef; bouwt nooit een ROM of het hoofdproject.
set -euo pipefail

kind="${1:-auto}"
mode="${2:---auto}"
if (($# > 2)); then
    echo "Gebruik: check.sh [auto|gcc|clang] [--auto|--direct|--cmake]" >&2
    exit 2
fi
case "$kind" in
    auto)
        if command -v gcc >/dev/null && command -v g++ >/dev/null; then
            kind=gcc
        elif command -v clang >/dev/null && command -v clang++ >/dev/null; then
            kind=clang
        else
            echo "Geen GCC/G++ of Clang/Clang++ beschikbaar in PATH." >&2
            exit 2
        fi
        ;;
    gcc|clang) ;;
    *)
        echo "Onbekende compilerkeuze: $kind (gebruik auto, gcc of clang)." >&2
        exit 2
        ;;
esac
case "$mode" in --auto|--direct|--cmake) ;; *)
    echo "Onbekende modus: $mode." >&2
    exit 2
    ;;
esac

if [[ "$kind" == gcc ]]; then
    cc=gcc
    cxx=g++
else
    cc=clang
    cxx=clang++
fi

# De gekozen compilerfamilie blijft consequent; geen menging van verschillende
# C/C++ ABI's of een overgeërfde, mogelijk onjuiste CC/CXX-configuratie.
for executable in "$cc" "$cxx"; do
    if ! command -v "$executable" >/dev/null; then
        echo "Ontbrekende compiler: $executable" >&2
        exit 2
    fi
done

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
workdir="$(mktemp -d "${TMPDIR:-/tmp}/native-compiler-check.XXXXXX")"
trap 'rm -rf -- "$workdir"' EXIT
echo "[Compiler] $kind; tijdelijke onafhankelijke proef."
"$cc" --version | sed -n '1p'
"$cxx" --version | sed -n '1p'

has_cmake=false
if command -v cmake >/dev/null && command -v ninja >/dev/null && command -v ctest >/dev/null; then
    has_cmake=true
fi
if [[ "$mode" == --cmake && "$has_cmake" != true ]]; then
    echo "CMake, Ninja en CTest zijn vereist voor --cmake." >&2
    exit 2
fi

if [[ "$mode" != --direct && "$has_cmake" == true ]]; then
    echo "[Proef] CMake + Ninja"
    cmake -S "$here" -B "$workdir/build" -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        "-DCMAKE_C_COMPILER=$cc" "-DCMAKE_CXX_COMPILER=$cxx"
    cmake --build "$workdir/build"
    ctest --test-dir "$workdir/build" --output-on-failure
else
    echo "[Proef] Rechtstreeks compileren en linken"
    suffix=""
    case "$(uname -s)" in MSYS*|MINGW*|CYGWIN*) suffix=".exe";; esac
    "$cc" -std=c11 -Wall -Wextra -Werror \
        -c "$here/probe.c" -o "$workdir/probe.o"
    "$cxx" -std=c++20 -Wall -Wextra -Werror \
        "$here/main.cpp" "$workdir/probe.o" -o "$workdir/probe$suffix"
    "$workdir/probe$suffix"
fi
echo "Geslaagd: alleen de onafhankelijke compilerproef is gevalideerd."
