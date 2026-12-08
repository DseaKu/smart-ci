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

# Reproducible build inputs: no clock time and no clone depth in the binary.
# SOURCE_DATE_EPOCH: GCC uses it for __DATE__/__TIME__ (commit time, not now).
SOURCE_DATE_EPOCH="$(git -C "${REPO_DIR}" log -1 --format=%ct)"
# Versions set explicitly; else Zephyr runs `git describe`, and a shallow
# clone without tags gives a SHA instead of the tag.
ZEPHYR_VERSION="$(sed -n 's/^ *revision: *//p' "${REPO_DIR}/west.yml" | head -1)"
APP_VERSION="$(git -C "${REPO_DIR}" describe --always --dirty --abbrev=12)"

echo "building ${TARGET} (board: ${BOARD}, zephyr: ${ZEPHYR_VERSION}, app: ${APP_VERSION})"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -e SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH}" \
    -v "${WS_DIR}:/ws" \
    -w /ws \
    smart-ci-build \
    west build -p always -b "${BOARD}" -d \
    "smart-ci/build/${TARGET}" smart-ci -- \
    -DBUILD_VERSION="${ZEPHYR_VERSION}" \
    -DAPP_BUILD_VERSION="${APP_VERSION}"
