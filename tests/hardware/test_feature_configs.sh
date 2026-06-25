#!/usr/bin/env bash
set -euo pipefail
repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$repo_root"

allowed='^(core|media|camera-mdg217|k3s-node|i2c-gpio-experimental|spi-gpio-experimental)$'
for cfg in armbian/userpatches/config-atomicpi-*.conf; do
    features=$(awk -F= '/^ATOMICPI_FEATURES=/{gsub(/"/, "", $2); print $2}' "$cfg" | tail -1)
    [[ -n "$features" ]] || features=core
    IFS=',' read -ra items <<< "$features"
    seen_core=0
    for item in "${items[@]}"; do
        [[ "$item" =~ $allowed ]] || { echo "unknown feature '$item' in $cfg" >&2; exit 1; }
        [[ "$item" == core ]] && seen_core=1
    done
    [[ $seen_core -eq 1 ]] || { echo "missing core in $cfg" >&2; exit 1; }
done
