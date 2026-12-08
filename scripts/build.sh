#!/usr/bin/env bash
# Build smart-ci in the Docker build image.
# Usage: scripts/build.sh <target>
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WS_DIR="$(dirname "${REPO_DIR}")"

if [ $# -ne 1 ]; then
    echo "usage: $0 <target>" >&2
    exit 1
fi

TARGET="$1"

case "${TARGET}" in
esp32c3) BOARD="esp32c3_supermini" ;;
native_sim) BOARD="native_sim/native/64" ;;
*)
    echo "unknown target: ${TARGET}" >&2
    exit 1
    ;;
esac
echo "building ${TARGET} (board: ${BOARD})"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -v "${WS_DIR}:/ws" \
    -w /ws \
    smart-ci-build \
    west build -p always -b "${BOARD}" -d \
    "smart-ci/build/${TARGET}" smart-ci
