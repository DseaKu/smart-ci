# 0001 – ESP32-C3 SuperMini is the main hardware target

- Status: accepted
- Date: 2026-12-04

## Context

Two boards are available: an ESP32-C3 SuperMini and an ESP32-S3 DevKitC-1 N16R8.
The project needs one main target for the build, the pipeline and the HIL tests.
The firmware is small. It needs a temperature value, a serial console and later Wi-Fi.

## Decision

The ESP32-C3 SuperMini is the main target.

## Alternatives

- **ESP32-S3 DevKitC-1 N16R8.** Xtensa LX7, two cores, PSRAM. It needs the
  Espressif-specific Xtensa toolchain. Dual core and PSRAM add special cases that this
  project does not need.
- **Both boards from the start.** More work in Phase 1 without new learning content.

## Consequences

- The C3 uses RISC-V with the standard `riscv64-zephyr-elf` GCC toolchain. It is easier
  to explain and to cache.
- One core gives fewer surprises in the firmware.
- The SuperMini has no USB-to-UART bridge. The internal USB-Serial-JTAG unit is the
  console and the flash interface. The device is `/dev/ttyACM0`. It disconnects and
  connects again after a reset. HIL tests must wait for the port.
- Zephyr may have no dedicated SuperMini board. Then we use `esp32c3_devkitm` with an overlay.
- The S3 can join the build matrix later. Then the matrix shows two CPU architectures.
