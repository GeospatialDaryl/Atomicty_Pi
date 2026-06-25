#!/usr/bin/env bash
set -euo pipefail
repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$repo_root"

required=(
  armbian/userpatches/overlay/etc/atomicpi/gpio-map.toml
  armbian/userpatches/overlay/etc/atomicpi/capabilities.toml
  armbian/userpatches/overlay/usr/local/sbin/atomicpi-hwcheck
  armbian/userpatches/overlay/usr/local/libexec/atomicpi/gpio-resolve
  armbian/userpatches/overlay/etc/systemd/system/atomicpi-hardware-check.service
)
for path in "${required[@]}"; do
    [[ -e "$path" ]] || { echo "missing $path" >&2; exit 1; }
done
