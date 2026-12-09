#!/usr/bin/env bash
# Smoke test: run the native_sim build and check the console output.
# Usage: scripts/run_native_sim.sh   (after scripts/build.sh native_sim)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WS_DIR="$(dirname "${REPO_DIR}")"
REPO_NAME="$(basename "${REPO_DIR}")"
LOG="${REPO_DIR}/build/native_sim/console.log"

# zephyr.exe is linked against the image glibc, so it runs in the image.
# -stop_at ends the run after 120 s of simulated time: no Ctrl+C in CI.
# -no-rt runs as fast as possible, not in real time: 120 s take < 1 s.
docker run --rm \
    --user "$(id -u):$(id -g)" \
    -v "${WS_DIR}:/ws" \
    -w /ws \
    smart-ci-build \
    "${REPO_NAME}/build/native_sim/zephyr/zephyr.exe" -stop_at=120 -no-rt | tee "${LOG}"

grep -q "smart-ci v.* booting" "${LOG}"
grep -q "^temp: " "${LOG}"

# Threshold 50.0 C: the simulated ramp gives 50.0 C (no warning),
# then 50.5 C, printed as 51 C (warning). Check both sides of the limit.
grep -A1 "^temp: 50 C$" "${LOG}" | grep -q "WARNING" && {
    echo "FAIL: warning at 50 C" >&2
    exit 1
}
grep -A1 "^temp: 51 C$" "${LOG}" | grep -q "WARNING: over threshold" || {
    echo "FAIL: no warning at 51 C" >&2
    exit 1
}
echo "smoke test passed"
