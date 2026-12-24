# Honeycomb Bravo Throttle Quadrant Hardware Mapping Reference (X-Plane 12 JSON)

This reference file belongs strictly to the `xplane12-honeycomb-bravo-json` skill and is intended for look-up when inspecting or editing `AFC_Bridge` JSON profile files (`Data` and `LEDs` sections) for **X-Plane 12**, matching `Default_Throttle.json`.

All indices in this document are **0-indexed**: `ByteIndex` (`0`–`4`), `BitIndex` (`0`–`7`), and `ButtonNumber` (`0`–`47`).

> **Profile Overrides & Aircraft Differences:** Individual aircraft profiles may repurpose, omit, or leave LED and button slots unassigned, and aircraft systems differ in how datarefs or commands behave. Always cross-check this reference against the target `.json` file and live simulator state before editing.

## 1. LED Matrix (`LEDs` Section: `ByteIndex` & `BitIndex`)

### Byte 0 — Bus / Master Power Gate

| `ByteIndex` | `BitIndex` | Physical Indicator | JSON / X-Plane Notes |
| :---: | :---: | :--- | :--- |
| `0` | `0` | Bus / Master LED Gate | Master power or bus gate (e.g., `sim/cockpit2/electrical/bus_volts:0 > 0` in `Default_Throttle.json`). |

### Byte 1 — Autopilot Mode Pushbutton LEDs

| `ByteIndex` | `BitIndex` | Physical Button LED |
| :---: | :---: | :--- |
| `1` | `0` | `HDG` |
| `1` | `1` | `NAV` |
| `1` | `2` | `APR` |
| `1` | `3` | `REV` |
| `1` | `4` | `ALT` |
| `1` | `5` | `VS` |
| `1` | `6` | `IAS` |
| `1` | `7` | `AUTO PILOT` |

### Byte 2 — Landing Gear LEDs & Top Annunciators

| `ByteIndex` | `BitIndex` | Physical Indicator |
| :---: | :---: | :--- |
| `2` | `0` | Left Gear — Green |
| `2` | `1` | Left Gear — Red |
| `2` | `2` | Nose / Center Gear — Green |
| `2` | `3` | Nose / Center Gear — Red |
| `2` | `4` | Right Gear — Green |
| `2` | `5` | Right Gear — Red |
| `2` | `6` | Master Warning |
| `2` | `7` | Engine Fire |

### Byte 3 — Annunciator Panel (Middle)

| `ByteIndex` | `BitIndex` | Physical Indicator |
| :---: | :---: | :--- |
| `3` | `0` | Low Oil Pressure |
| `3` | `1` | Low Fuel Pressure |
| `3` | `2` | Anti-Ice |
| `3` | `3` | Starter Engaged |
| `3` | `4` | APU |
| `3` | `5` | Master Caution |
| `3` | `6` | Vacuum Pressure |
| `3` | `7` | Hydraulic Pressure |

### Byte 4 — Annunciator Panel (Bottom)

| `ByteIndex` | `BitIndex` | Physical Indicator |
| :---: | :---: | :--- |
| `4` | `0` | Auxiliary Fuel |
| `4` | `1` | Parking Brake |
| `4` | `2` | Low Volts |
| `4` | `3` | Door |

## 2. Button, Switch & Knob Mapping (`Data` Section: `ButtonNumber`)

| `ButtonNumber` (0-Indexed) | Physical Control |
| :---: | :--- |
| `0` | Autopilot — `HDG` button |
| `1` | Autopilot — `NAV` button |
| `2` | Autopilot — `APR` button |
| `3` | Autopilot — `REV` button |
| `4` | Autopilot — `ALT` button |
| `5` | Autopilot — `VS` button |
| `6` | Autopilot — `IAS` button |
| `7` | Autopilot — `AUTO PILOT` button |
| `8` | Lever #2 — `TOGA` button (Commercial throttle) |
| `9` | Lever #3 — Reverser handle / switch |
| `10` | Lever #4 — Reverser handle / switch |
| `11` | Lever #5 — Reverser handle / switch |
| `12` | Autopilot Right Knob — Increase (`INCR`) |
| `13` | Autopilot Right Knob — Decrease (`DECR`) |
| `14` | Flap Lever — Down |
| `15` | Flap Lever — Up |
| `16` | Autopilot Left Selector Knob — `IAS` |
| `17` | Autopilot Left Selector Knob — `CRS` |
| `18` | Autopilot Left Selector Knob — `HDG` |
| `19` | Autopilot Left Selector Knob — `VS` |
| `20` | Autopilot Left Selector Knob — `ALT` |
| `21` | Trim Wheel — Nose Down |
| `22` | Trim Wheel — Nose Up |
| `23` | Lever #1 Detent |
| `24` | Lever #2 Detent |
| `25` | Lever #3 Detent |
| `26` | Lever #4 Detent |
| `27` | Lever #5 Detent |
| `28` | Lever #1 — `GA / TOGA` button (GA throttle) |
| `29` | Lever #3 — Commercial Lever `TOGA` button |
| `30` | Gear Lever — Up |
| `31` | Gear Lever — Down |
| `32` | Lever #6 Detent |
| `33` | Rocker Switch #1 — Up |
| `34` | Rocker Switch #1 — Down |
| `35` | Rocker Switch #2 — Up |
| `36` | Rocker Switch #2 — Down |
| `37` | Rocker Switch #3 — Up |
| `38` | Rocker Switch #3 — Down |
| `39` | Rocker Switch #4 — Up |
| `40` | Rocker Switch #4 — Down |
| `41` | Rocker Switch #5 — Up |
| `42` | Rocker Switch #5 — Down |
| `43` | Rocker Switch #6 — Up |
| `44` | Rocker Switch #6 — Down |
| `45` | Rocker Switch #7 — Up |
| `46` | Rocker Switch #7 — Down |
| `47` | Lever #2 — Reverser handle / switch |