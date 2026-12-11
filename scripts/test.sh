#!/usr/bin/env bash
# Run all unit tests with twister in the build image.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WS_DIR="$(dirname "${REPO_DIR}")"

# Same container setup as build.sh; files stay owned by the user
# twister: -T tests, -p board, -O reports (JUnit: twister.xml)
docker run --rm \
    --user "$(id -u):$(id -g)" \
    -e HOME=/tmp \
    -v "${WS_DIR}:/ws" \
    -w /ws \
    smart-ci-build \
    west twister \
    -T smart-ci/tests \
    -p native_sim/native/64 \
    -O smart-ci/twister-out \
    --inline-logs
