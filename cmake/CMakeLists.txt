cmake_minimum_required(VERSION 3.25)
project(demo LANGUAGES C)
add_executable(demo     main.c)
target_compile_options(demo PRIVATE -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Wdouble-promotion -Wnull-dereference)
