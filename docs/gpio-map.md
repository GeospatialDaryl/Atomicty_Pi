# Atomic Pi GPIO Map

The Atomic Pi GPIO mapping is treated as a versioned compatibility assumption, not as a fixed Linux ABI. Legacy global GPIO numbers are **not stable** and must not be used by new services or documentation. Use the runtime resolver instead:

```bash
/usr/local/libexec/atomicpi/gpio-resolve XMOS_RESET
/usr/local/libexec/atomicpi/gpio-resolve AU_MIC_SEL
```

## Logical signals

| Logical signal | Legacy controller/line | Direction policy | Status | Notes |
|---|---:|---|---|---|
| `XMOS_RESET` | `gpiochip1` line `8` | output, service-owned | conditional | Hold XMOS audio processor out of reset only after resolver validation. |
| `AU_MIC_SEL` | `gpiochip1` line `0` | output, service-owned | conditional | Select microphone input only after XMOS reset validation. |
| `VOLUME_UP` | `gpiochip1` line `7` | read-only | discovery-only | Button validation must not change state. |
| `VOLUME_DOWN` | `gpiochip1` line `5` | read-only | discovery-only | Button validation must not change state. |
| `ISH_GPIO_0` | `gpiochip3` line `21` | user-controlled by explicit request | discovery-only | Expansion/header GPIO. |
| `ISH_GPIO_1` | `gpiochip3` line `18` | user-controlled by explicit request | discovery-only | Expansion/header GPIO; possible status LED use must be validated. |
| `ISH_GPIO_2` | `gpiochip3` line `24` | user-controlled by explicit request | discovery-only | Expansion/header GPIO; possible status LED use must be validated. |
| `ISH_GPIO_3` | `gpiochip3` line `15` | user-controlled by explicit request | discovery-only | Expansion/header GPIO. |
| `ISH_GPIO_4` | `gpiochip3` line `22` | user-controlled by explicit request | discovery-only | Expansion/header GPIO. |
| `ISH_GPIO_7` | `gpiochip3` line `16` | user-controlled by explicit request | discovery-only | Expansion/header GPIO. |
| `I2C2_3P3_SDA` | `gpiochip0` line `62` | reference only | experimental | Do not bit-bang by default. |
| `I2C2_3P3_SCL` | `gpiochip0` line `66` | reference only | experimental | Do not bit-bang by default. |
| `BN_INT` | `gpiochip1` line `17` | discovery only | discovery-only | Function/device association is not proven. |
| `BN_RESET` | `gpiochip1` line `25` | discovery only | discovery-only | Function/device association is not proven. |

## 26-pin header policy

Physical pin assignments vary across diagrams and adapter boards; validate against the hardware reference before driving any line. For v0.2, expansion lines are documented as discovery-only unless a test report proves electrical behavior, voltage level, and safe direction. Treat all header signals as 3.3 V logic unless a board schematic and measurement prove otherwise. Never connect 5 V logic directly to GPIO inputs.

## Resolver requirements

The resolver must verify that expected controllers are present, controller labels and line counts match a recognized layout, requested lines exist, requested lines are not already owned by an unsafe consumer, and the requested direction is allowed for the logical signal. If any check is uncertain, it must return a failure JSON document and avoid changing hardware state.
