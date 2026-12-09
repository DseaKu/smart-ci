#!/usr/bin/env bash
# Flash zephyr.bin to the ESP32-C3 and open the serial console.
# Usage: scripts/flash.sh [folder with zephyr.bin]   (default: build/esp32c3/zephyr)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIR="${1:-${REPO_DIR}/build/esp32c3/zephyr}"

# A CI artifact has SHA256SUMS: check the download before flashing
if [ -f "${DIR}/SHA256SUMS" ]; then
    (cd "${DIR}" && shasum -a 256 -c SHA256SUMS)
fi

# The ESP32-C3 USB-Serial-JTAG port (macOS: cu.usbmodem*, Linux: ttyACM*)
PORT="$(find /dev -maxdepth 1 \( -name "cu.usbmodem*" -o -name "ttyACM*" \) 2>/dev/null | head -1)"
if [ -z "${PORT}" ]; then
    echo "no board found: connect the ESP32-C3 by USB" >&2
    exit 1
fi
echo "flashing ${DIR}/zephyr.bin to ${PORT}"

pipx run esptool==5.7.0 --chip esp32c3 --port "${PORT}" \
    write-flash 0x0 "${DIR}/zephyr.bin"

echo "serial console: quit with Ctrl+]"
pipx run --spec pyserial==3.5 pyserial-miniterm "${PORT}" 115200
