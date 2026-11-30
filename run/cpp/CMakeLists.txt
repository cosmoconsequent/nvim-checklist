cmake_minimum_required(VERSION 3.25...4.4)
project(run_cpp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(FetchContent)
FetchContent_Declare(
  googletest
  GIT_REPOSITORY https://github.com/google/googletest.git
  GIT_TAG v1.17.0
)
FetchContent_MakeAvailable(googletest)

add_library(stack INTERFACE)
target_include_directories(stack INTERFACE ${CMAKE_CURRENT_SOURCE_DIR})

add_executable(app main.cpp)
target_link_libraries(app PRIVATE stack)
target_compile_options(app PRIVATE -Wall -Wextra -Wpedantic)

enable_testing()
add_executable(stack_test stack_test.cpp)
target_link_libraries(stack_test PRIVATE stack GTest::gtest_main)
include(GoogleTest)
gtest_discover_tests(stack_test)
