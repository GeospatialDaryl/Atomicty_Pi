# Atomic Pi Hardware Capability Integration Specification

**Repository:** `GeospatialDaryl/Atomicty_Pi`  
**Document status:** Proposed implementation specification  
**Target:** Armbian `uefi-x86` overlay for Digital Loggers Atomic Pi  
**Primary release target:** v0.2 hardware-capability baseline  
**Last updated:** 2026-06-24

This document defines the v0.2 hardware-capability baseline for the Atomic Pi Armbian `uefi-x86` overlay. The implementation must remain an Armbian userpatches overlay, not an Armbian fork, and must keep optional capabilities isolated from the default image path.

## Capability goals

| Capability | Minimum behavior |
|---|---|
| Board identity | Detect a compatible Atomic Pi system and report hardware, firmware, and kernel identity. |
| GPIO safety | Resolve required GPIO lines at runtime and fail closed if mapping is uncertain. |
| Audio | Assert XMOS reset and microphone selection safely; verify ALSA device enumeration and optional playback/capture. |
| Header/buttons | Document, expose, and validate known expansion GPIOs and volume-button lines without changing their state by default. |
| I²C / IMU | Discover usable I²C adapters and report candidate BNO055 addresses without asserting that an IMU is present. |
| Serial | Validate `ttyS0` console availability and document CN10 serial parameters. |
| Networking | Collect evidence for Ethernet, Wi-Fi, and Bluetooth enumeration; do not claim operational status until tested. |
| Media | Validate Intel DRM/VA-API availability and support a non-destructive FFmpeg probe. |
| Optional MDG-217 camera | Provide a separately enabled feature path for firmware, udev initialization, capture verification, and optional H.264 support. |
| Optional k3s node role | Provide a separately enabled deployment profile with container runtime prerequisites, no embedded credentials, and resource-conscious defaults. |
| Evidence | Emit JSON and human-readable test reports for first boot and on-demand validation. |

## Feature model

`ATOMICPI_FEATURES` is the authoritative comma-separated feature variable. `core` is always enabled. Supported values are `core`, `media`, `camera-mdg217`, `k3s-node`, `i2c-gpio-experimental`, and `spi-gpio-experimental`. Unknown values must fail the build. Experimental bit-banged buses must be explicit and must never be enabled by the core profile.

## Runtime contracts

`atomicpi-hwcheck [--quick|--full] [--json PATH] [--human PATH] [--strict]` emits versioned JSON and human-readable reports under `/var/lib/atomicpi/reports/`, updates stable `latest.json` and `latest.txt` symlinks when it owns the output path, and exits with: `0` pass, `1` required check failure, `2` invocation/configuration error, `3` uncertain board mapping, or `4` optional feature failure.

`gpio-resolve <logical-signal>` resolves logical signals from `/etc/atomicpi/gpio-map.toml`, checks the runtime GPIO topology with libgpiod tools where available, and fails closed when controller labels, line counts, or line ownership are uncertain.

## Safety rules

- Do not use global GPIO numbers such as `349` or `341` as a stable API.
- Do not enable bit-banged I²C/SPI buses by default.
- Do not apply legacy GeoCam kernel patches by default.
- Do not embed private k3s tokens, SSH keys, Wi-Fi credentials, camera blobs without provenance, or other secrets.
- First-boot validation must be non-destructive and bounded.
- Hardware support claims must be evidence-backed and distinguish assumptions from validated behavior.

## Delivery phases

1. Repository preparation: documentation, feature contracts, lint/smoke tests, no runtime behavior changes beyond safe validation scaffolding.
2. Core hardware validation: quick report generation and first-boot integration.
3. GPIO resolver and audio hardening: runtime mapping checks and fail-closed audio controls.
4. Media validation: opt-in VA-API/FFmpeg checks.
5. Sensor discovery: safe I²C/IIO reporting and no default bit-banged buses.
6. Optional camera: opt-in MDG-217 activation and capture validation.
7. Optional k3s node: join-free node preparation with secure local enrollment.
