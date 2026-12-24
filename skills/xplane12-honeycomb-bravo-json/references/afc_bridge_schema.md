# AFC_Bridge Bravo JSON Schema & Execution Rules

Reference schema for Honeycomb Bravo Throttle Quadrant (`AFC_Bridge`) JSON profiles in X-Plane 12.

## Indexing Conventions (Critical)
- `ButtonNumber`: **0-indexed** (e.g., `0` corresponds to X-Plane `Btn 0` / hardware `ButtonID` `1`; cross-check against `bravo_json_hardware_mapping.md` and the target profile).
- `ByteIndex`: **1-indexed** (starts at `1` on the Bravo LED report).
- `BitIndex`: **0-indexed** (starts at `0` within each byte).

## Profile Hierarchy (Top to Bottom)
An `AFC_Bridge` profile JSON is a single root object with profile metadata and device settings alongside the `Data` and `LEDs` arrays:
- **Root (`{}`)**: `Version`, `SaveName`, `Data` (`[]`), `LEDs` (`[]`), `ConfiguratorSettings` (`{}`).
- **`Data[n]` (Input binding)**:
  - `ButtonNumber` (0-indexed)
  - `PressEvent[i]` & `ReleaseEvent[i]`:
    - `Variables[k]` (unconditional actions executed when the event fires)
    - `Variable`, `Value`, `Condition`, `ConditionValue` (event-level fields)
    - `Conditions[j]` (conditional rule + optional `Variable`/`Value`/`VariableBoundaries` action)
    - `Repeat`
- **`LEDs[m]` (Annunciator binding)**:
  - `ByteIndex` (1-indexed), `BitIndex` (0-indexed), `ConditionLogic` (`"AND"`, `"OR"`, or `""`)
  - `Conditions[j]` (`Condition`, `ConditionValue`, optional `ConditionIsCustom`)
- **`ConfiguratorSettings` (`{}`)**: Device object (such as `"device": "Bravo Throttle Quadrant"`).

## Ground-Truth & Example Rules
- Treat the user's target/pasted `.json` file as authoritative for exact key names, nesting, types, and field presence.
- Sample datarefs/commands in the example below (such as `laminar/B738/...`) are **illustrative examples only**—never assume they are expected or required in every aircraft profile.
- Use `"ConditionIsCustom": false` for all X-Plane/aircraft datarefs, and `"ConditionIsCustom": true` only for internal `AFC_Bridge` (`INT:...`) variables.

```json
{
  "Version": "1.0",
  "SaveName": "example_profile",
  "Data": [
    {
      "ButtonNumber": 0,
      "PressEvent": [
        {
          "Variables": [],
          "Variable": "",
          "Value": "",
          "Condition": "",
          "ConditionValue": "",
          "Conditions": [],
          "Repeat": false
        }
      ],
      "ReleaseEvent": [
        {
          "Variables": [],
          "Variable": "",
          "Value": "",
          "Condition": "",
          "ConditionValue": "",
          "Conditions": [],
          "Repeat": false
        }
      ]
    },
    {
      "ButtonNumber": 9,
      "PressEvent": [
        {
          "Variables": [],
          "Variable": "",
          "Value": "",
          "Condition": "",
          "ConditionValue": "",
          "Conditions": [
            {
              "Variable": "sim/engines/thrust_reverse_toggle_1",
              "Value": "",
              "VariableIsCustom": false,
              "VariableBoundaries": {
                "MinValue": "",
                "MaxValue": "",
                "Clamp": false
              },
              "Condition": "sim/cockpit2/annunciators/reverser_on:0",
              "ConditionValue": "0",
              "ConditionIsCustom": false
            }
          ],
          "Repeat": false
        }
      ],
      "ReleaseEvent": [
        {
          "Variables": [],
          "Variable": "",
          "Value": "",
          "Condition": "",
          "ConditionValue": "",
          "Conditions": [
            {
              "Variable": "sim/engines/thrust_reverse_toggle_1",
              "Value": "",
              "VariableIsCustom": false,
              "VariableBoundaries": {
                "MinValue": "",
                "MaxValue": "",
                "Clamp": false
              },
              "Condition": "sim/cockpit2/annunciators/reverser_on:0",
              "ConditionValue": "1",
              "ConditionIsCustom": false
            }
          ],
          "Repeat": false
        }
      ]
    }
  ],
  "LEDs": [
    {
      "ByteIndex": 1,
      "BitIndex": 3,
      "ConditionLogic": "OR",
      "Conditions": [
        {
          "Condition": "laminar/B738/autopilot/lnav_status",
          "ConditionValue": ">=1"
        },
        {
          "Condition": "laminar/B738/engines/thrust_reverser_deploy_ratio:0",
          "ConditionValue": ">=1"
        },
        {
          "Condition": "laminar/B738/engines/thrust_reverser_deploy_ratio:1",
          "ConditionValue": ">=1"
        }
      ]
    }
  ],
  "ConfiguratorSettings": {
    "device": "Bravo Throttle Quadrant"
  }
}
```

## `Variables` vs. `Conditions` Semantics
- **Top-level `PressEvent[i].Variables` / `ReleaseEvent[i].Variables`:** Runs unconditionally when that event fires (keep `[]` when delegated to X-Plane `.prf` or gated inside `Conditions`).
- **Entries inside `Conditions`:** Evaluates `Condition` against `ConditionValue` and, when a `Variable` is present on that entry, executes/sets that `Variable` (`Value`, `VariableIsCustom`, `VariableBoundaries`). Keep verified-working `Conditions` action blocks intact unless changing behavior or fixing a bug.

## Normalization & Conflict Rules
- Keep each `ButtonNumber` in `Data` and each `(ByteIndex, BitIndex)` in `LEDs` unique.
- Optional style normalization (only when verified on reload and kept separate from functional changes): single-condition entries may use `"ConditionLogic": ""` instead of `"AND"`, and empty/default fields can be normalized consistently.