cmake_minimum_required(VERSION 3.22.1)
project("pulsetap_vision")

add_library(
    pulsetap_vision
    SHARED
    pulsetap_vision.cpp
)

find_library(log-lib log)
find_library(jnigraphics-lib jnigraphics)

target_compile_options(pulsetap_vision PRIVATE -O3 -std=c++17)

target_link_libraries(
    pulsetap_vision
    ${jnigraphics-lib}
    ${log-lib}
)
