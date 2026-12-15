cmake_minimum_required(VERSION 3.21)
project(PortableNativeCompilerCheck LANGUAGES C CXX)

add_executable(portable_compiler_check probe.c main.cpp)
set_target_properties(portable_compiler_check PROPERTIES
    C_STANDARD 11
    C_STANDARD_REQUIRED ON
    C_EXTENSIONS OFF
    CXX_STANDARD 20
    CXX_STANDARD_REQUIRED ON
    CXX_EXTENSIONS OFF
)
enable_testing()
add_test(NAME portable_compiler_check COMMAND portable_compiler_check)
