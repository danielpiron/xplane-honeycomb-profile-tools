# Honeycomb Bravo Throttle Quadrant Hardware Mapping Reference (X-Plane 12 JSON)

This reference file belongs strictly to the `xplane12-honeycomb-bravo-json` skill and is intended for look-up when inspecting or editing Honeycomb Configurator / `AFC_Bridge` JSON profile files (`Data` and `LEDs` sections) for **X-Plane 12**.

Use this file to establish standard hardware coordinates (`ByteIndex` / `BitIndex` and `ButtonID`), and confirm exact mappings and values against the target `.json` profile and live X-Plane 12 simulator state.

> **Profile Overrides & Aircraft Differences:** Individual aircraft profiles may repurpose, omit, or leave LED and button slots unassigned, and aircraft systems differ in how datarefs or commands behave. Always cross-check this reference against the target `.json` file and live simulator state before editing.

---

## 1. LED Matrix (`LEDs` Section: `ByteIndex` & `BitIndex`)

Honeycomb Bravo LEDs are addressed by `ByteIndex` (0-based byte offset) and `BitIndex` (0-7 bit within that byte).

### Byte 0 — Bus / Master Power Gate
| `ByteIndex` | `BitIndex` | Physical Indicator | JSON / X-Plane Notes |
| :---: | :---: | :--- | :--- |
| `0` | `0` | Bus / Master LED Gate | Often used as a master power or bus gate in starter profiles; verify how your X-Plane 12 aircraft or profile models electrical bus availability and lighting states. |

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

---

## 2. Button, Switch & Knob Mapping (`Data` Section: `ButtonID`)

> **1-Based vs. 0-Based Indexing:** Configurator JSON `ButtonID` values are typically **1-based (`1`–`48`)**, whereas X-Plane's joystick UI shows **0-based (`Btn 0`–`Btn 47`)** (`ButtonID = X-Plane Btn + 1`). Verify a known control in your local `.json` file before bulk edits.

| `ButtonID` (1-Based) | X-Plane UI (0-Based) | Physical Control |
| :---: | :---: | :--- |
| `1` | `Btn 0` | Autopilot — `HDG` button |
| `2` | `Btn 1` | Autopilot — `NAV` button |
| `3` | `Btn 2` | Autopilot — `APR` button |
| `4` | `Btn 3` | Autopilot — `REV` button |
| `5` | `Btn 4` | Autopilot — `ALT` button |
| `6` | `Btn 5` | Autopilot — `VS` button |
| `7` | `Btn 6` | Autopilot — `IAS` button |
| `8` | `Btn 7` | Autopilot — `AUTO PILOT` button |
| `9` | `Btn 8` | Lever #2 — `TOGA` button (Commercial throttle) |
| `10` | `Btn 9` | Lever #3 — Reverser handle / switch |
| `11` | `Btn 10` | Lever #4 — Reverser handle / switch |
| `12` | `Btn 11` | Lever #5 — Reverser handle / switch |
| `13` | `Btn 12` | Autopilot Right Knob — Increase (`INCR`) |
| `14` | `Btn 13` | Autopilot Right Knob — Decrease (`DECR`) |
| `15` | `Btn 14` | Flap Lever — Down |
| `16` | `Btn 15` | Flap Lever — Up |
| `17` | `Btn 16` | Autopilot Left Selector Knob — `IAS` |
| `18` | `Btn 17` | Autopilot Left Selector Knob — `CRS` |
| `19` | `Btn 18` | Autopilot Left Selector Knob — `HDG` |
| `20` | `Btn 19` | Autopilot Left Selector Knob — `VS` |
| `21` | `Btn 20` | Autopilot Left Selector Knob — `ALT` |
| `22` | `Btn 21` | Trim Wheel — Nose Down |
| `23` | `Btn 22` | Trim Wheel — Nose Up |
| `24` | `Btn 23` | Lever #1 Detent |
| `25` | `Btn 24` | Lever #2 Detent |
| `26` | `Btn 25` | Lever #3 Detent |
| `27` | `Btn 26` | Lever #4 Detent |
| `28` | `Btn 27` | Lever #5 Detent |
| `29` | `Btn 28` | Lever #1 — `GA / TOGA` button (GA throttle) |
| `30` | `Btn 29` | Lever #3 — Commercial Lever `TOGA` button |
| `31` | `Btn 30` | Gear Lever — Up |
| `32` | `Btn 31` | Gear Lever — Down |
| `33` | `Btn 32` | Lever #6 Detent |
| `34` | `Btn 33` | Rocker Switch #1 — Up |
| `35` | `Btn 34` | Rocker Switch #1 — Down |
| `36` | `Btn 35` | Rocker Switch #2 — Up |
| `37` | `Btn 36` | Rocker Switch #2 — Down |
| `38` | `Btn 37` | Rocker Switch #3 — Up |
| `39` | `Btn 38` | Rocker Switch #3 — Down |
| `40` | `Btn 39` | Rocker Switch #4 — Up |
| `41` | `Btn 40` | Rocker Switch #4 — Down |
| `42` | `Btn 41` | Rocker Switch #5 — Up |
| `43` | `Btn 42` | Rocker Switch #5 — Down |
| `44` | `Btn 43` | Rocker Switch #6 — Up |
| `45` | `Btn 44` | Rocker Switch #6 — Down |
| `46` | `Btn 45` | Rocker Switch #7 — Up |
| `47` | `Btn 46` | Rocker Switch #7 — Down |
| `48` | `Btn 47` | Lever #2 — Reverser handle / switch |