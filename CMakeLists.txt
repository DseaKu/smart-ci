cmake_minimum_required(VERSION 3.20.0)

find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})

project(smart-ci)

target_sources(app PRIVATE
    src/main.c
    src/sensor_data.c
)

if(CONFIG_BOARD_NATIVE_SIM)
    target_sources(app PRIVATE src/temp_source_sim.c)
else()
    target_sources(app PRIVATE src/temp_source_esp32.c)
endif()
