#!/usr/bin/env bash
# Smoke test: run the native_sim build and check the console output.
# Usage: scripts/run_native_sim.sh   (after scripts/build.sh native_sim)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WS_DIR="$(dirname "${REPO_DIR}")"
REPO_NAME="$(basename "${REPO_DIR}")"
LOG="${REPO_DIR}/build/native_sim/console.log"

# zephyr.exe is linked against the image glibc, so it runs in the image.
# -stop_at ends the run after 5 s of simulated time: no Ctrl+C in CI.
docker run --rm \
    --user "$(id -u):$(id -g)" \
    -v "${WS_DIR}:/ws" \
    -w /ws \
    smart-ci-build \
    "${REPO_NAME}/build/native_sim/zephyr/zephyr.exe" -stop_at=5 | tee "${LOG}"

grep -q "smart-ci v.* booting" "${LOG}"
grep -q "^temp: " "${LOG}"
echo "smoke test passed"
