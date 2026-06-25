#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd -- "${SCRIPT_DIR}/.." && pwd)
ARMBIAN_BUILD_DIR=${ARMBIAN_BUILD_DIR:-${HOME}/src/armbian-build}
cd "${ARMBIAN_BUILD_DIR}"
./compile.sh build USERPATCHES_PATH="${REPO_ROOT}/armbian/userpatches" atomicpi-camera-mdg217
