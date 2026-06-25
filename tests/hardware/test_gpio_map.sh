#!/usr/bin/env bash
set -euo pipefail
repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
map="$repo_root/armbian/userpatches/overlay/etc/atomicpi/gpio-map.toml"
resolver="$repo_root/armbian/userpatches/overlay/usr/local/libexec/atomicpi/gpio-resolve"

[[ -r "$map" ]]
for signal in XMOS_RESET AU_MIC_SEL VOLUME_UP VOLUME_DOWN ISH_GPIO_0 ISH_GPIO_1 ISH_GPIO_2 ISH_GPIO_3 ISH_GPIO_4 ISH_GPIO_7; do
    grep -q "^\[signals.${signal}\]" "$map"
    ATOMICPI_GPIO_MAP="$map" "$resolver" "$signal" | python3 -m json.tool >/dev/null
done
