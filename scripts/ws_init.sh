#!/usr/bin/env bash
# Create or update the west workspace in the parent folder of this repo.
# Usage: scripts/ws_init.sh
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WS_DIR="$(dirname "${REPO_DIR}")"
REPO_NAME="$(basename "${REPO_DIR}")"

run() {
    docker run --rm \
        --user "$(id -u):$(id -g)" \
        -e HOME=/tmp \
        -v "${WS_DIR}:/ws" \
        -w /ws \
        smart-ci-build "$@"
}

# west init only once; a restored CI cache already has .west/
if [ ! -d "${WS_DIR}/.west" ]; then
    run west init -l "${REPO_NAME}"
fi

# Shallow, only the projects in west.yml: faster and smaller in CI
run west update --narrow -o=--depth=1
