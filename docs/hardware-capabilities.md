# Atomic Pi Hardware Capabilities

Capability states used by this project:

- `supported`: implementation exists and is expected to work when documented prerequisites are met.
- `validated`: physical Atomic Pi evidence proves the capability on a dated build.
- `conditional`: implementation exists, but acceptance requires attached hardware or a manual functional test.
- `experimental`: opt-in only; may change and must not affect default images.
- `discovery-only`: inventory is collected, but the project does not claim functional support.
- `unsupported`: intentionally not enabled.

| Capability | State | Evidence required |
|---|---|---|
| Board identity report | supported | `atomicpi-hwcheck --quick` JSON with OS, kernel, DMI/UEFI, PCI, USB, and feature data. |
| GPIO topology inventory | supported | `gpioinfo`/chip metadata captured and checked against `gpio-map.toml`. |
| XMOS reset control | conditional | Resolver pass for `XMOS_RESET` plus ALSA/USB XMOS enumeration. |
| Microphone selection | conditional | Resolver pass for `AU_MIC_SEL`, active service state, and optional capture test. |
| Volume buttons | discovery-only | Read-only event observation with no line direction changes. |
| Expansion header GPIO | discovery-only | Electrical validation, safe direction policy, and dated report. |
| BNO055 / IMU | discovery-only | I²C/IIO driver binding and reproducible live sensor values. |
| Serial CN10 / `ttyS0` | conditional | Device presence, kernel command-line evidence, and loopback/operator validation. |
| Ethernet | conditional | Device enumeration plus link and connectivity test. |
| Wi-Fi | conditional | Device enumeration plus explicit network test without storing credentials. |
| Bluetooth | conditional | Device enumeration plus explicit pairing/controller test. |
| DRM render node | conditional | `/dev/dri/renderD*`, GPU PCI identity, and active driver evidence. |
| VA-API | conditional | `vainfo` and optional generated FFmpeg probe when `media` is enabled. |
| MDG-217 raw capture | conditional | Camera VID:PID detection, asset checksum verification, and capture test. |
| MDG-217 H.264 | experimental | Userspace plugin build and stream test; no default kernel patch. |
| k3s node preparation | supported | Join-free prerequisite check and no embedded cluster credentials. |
| Bit-banged I²C/SPI | experimental | Explicit feature flag, electrical validation, and regression evidence. |
