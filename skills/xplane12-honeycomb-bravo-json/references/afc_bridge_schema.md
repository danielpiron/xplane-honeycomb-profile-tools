# AFC_Bridge Bravo JSON Schema & Execution Rules

Reference schema for Honeycomb Bravo Throttle Quadrant (`AFC_Bridge`) JSON profiles in X-Plane 12, aligned with `Default_Throttle.json`.

## Indexing Conventions (Critical)

All JSON indices are **0-indexed**:

* `ButtonNumber`: **0-indexed** (`0`–`47`).
* `ByteIndex`: **0-indexed** (`0` = bus/master power gate, `1`–`4` = LED banks).
* `BitIndex`: **0-indexed** (`0`–`7`) within each byte.
* Array slice (`:N`): **0-indexed** (`:0`..`:len-1`), bounded by the `len` reported by `xp-query.py`.

## Profile Hierarchy (Top to Bottom)

An `AFC_Bridge` profile JSON is a single root object matching `Default_Throttle.json`:

* **Root (`{}`)**:
  * `Version` (integer, e.g. `1`)
  * `SaveName` (string)
  * `Data` (`[]`)
  * `LEDs` (`[]`)
  * `ConfiguratorSettings` (`{"device": "Bravo Throttle Quadrant"}`)
* **`Data[n]` (Input binding)**:
  * `ButtonNumber` (0-indexed integer `0`–`47`)
  * `PressEvent` (`[]` when unused; array of event objects when bound)
  * `ReleaseEvent` (`[]` when unused; array of event objects when bound)
  * Event object keys:
    * `Variables` (array of unconditional actions executed when the event fires)
    * `Variable`, `Value`, `Name`, `Condition`, `ConditionValue`, `ConditionLogic` (strings)
    * `Conditions` (array of conditional rules with optional `Variable` / `Value` / `VariableIsCustom` / `VariableBoundaries` action)
    * `Repeat` (integer, e.g. `0` for single press, `3` for rotary repeat)
* **`LEDs[m]` (Annunciator binding)**:
  * `ByteIndex` (0-indexed integer `0`–`4`)
  * `BitIndex` (0-indexed integer `0`–`7`)
  * `ConditionLogic` (`""` for single condition, `"AND"` or `"OR"` for multiple)
  * `Conditions[j]` (`Condition`, `ConditionValue`, `ConditionIsCustom`)

## Ground-Truth & Example Rules

* Treat `Default_Throttle.json` and the target `.json` file as authoritative for exact key names, nesting, value types, and field presence.
* Use `"ConditionIsCustom": false` for **all** X-Plane/aircraft datarefs, and `"ConditionIsCustom": true` (and `"VariableIsCustom": true` when writing) **only** for internal `AFC_Bridge` variables (such as `"INT:FCU_SELECTOR, string"`).

```json
{
  "Version": 1,
  "SaveName": "example_profile",
  "Data": [
    {
      "ButtonNumber": 0,
      "PressEvent": [],
      "ReleaseEvent": []
    },
    {
      "ButtonNumber": 12,
      "PressEvent": [
        {
          "Variables": [],
          "Variable": "",
          "Value": "",
          "Name": "AP_INCREASE",
          "Condition": "",
          "ConditionValue": "",
          "ConditionLogic": "",
          "Conditions": [
            {
              "Variable": "sim/autopilot/altitude_up",
              "Value": "",
              "VariableIsCustom": false,
              "VariableBoundaries": {
                "MinValue": "",
                "MaxValue": "",
                "Clamp": false
              },
              "Condition": "INT:FCU_SELECTOR, string",
              "ConditionValue": "ALT",
              "ConditionIsCustom": true
            }
          ],
          "Repeat": 3
        }
      ],
      "ReleaseEvent": []
    },
    {
      "ButtonNumber": 16,
      "PressEvent": [
        {
          "Variables": [
            {
              "Variable": "INT:FCU_SELECTOR, string",
              "Value": "IAS",
              "VariableIsCustom": true,
              "VariableBoundaries": {
                "MinValue": "",
                "MaxValue": "",
                "Clamp": false
              }
            }
          ],
          "Variable": "",
          "Value": "",
          "Name": "",
          "Condition": "",
          "ConditionValue": "",
          "ConditionLogic": "",
          "Conditions": [],
          "Repeat": 0
        }
      ],
      "ReleaseEvent": []
    }
  ],
  "LEDs": [
    {
      "ByteIndex": 0,
      "BitIndex": 0,
      "ConditionLogic": "",
      "Conditions": [
        {
          "Condition": "sim/cockpit2/electrical/bus_volts:0",
          "ConditionValue": ">0",
          "ConditionIsCustom": false
        }
      ]
    },
    {
      "ByteIndex": 2,
      "BitIndex": 1,
      "ConditionLogic": "AND",
      "Conditions": [
        {
          "Condition": "sim/flightmodel2/gear/deploy_ratio:1",
          "ConditionValue": "<1.0",
          "ConditionIsCustom": false
        },
        {
          "Condition": "sim/flightmodel2/gear/deploy_ratio:1",
          "ConditionValue": ">0",
          "ConditionIsCustom": false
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

* **Top-level `PressEvent[i].Variables` / `ReleaseEvent[i].Variables`:** Runs unconditionally when that event fires (keep `[]` when delegated to X-Plane `.prf` or gated inside `Conditions`).
* **Entries inside `Conditions`:** Evaluates `Condition` against `ConditionValue` and, when a `Variable` is present on that entry, executes/sets that `Variable` (`Value`, `VariableIsCustom`, `VariableBoundaries`). Keep verified-working `Conditions` action blocks intact unless changing behavior or fixing a bug.

## Normalization & Conflict Rules

* Keep each `ButtonNumber` in `Data` and each `(ByteIndex, BitIndex)` in `LEDs` unique.
* Single-condition `LEDs` entries use `"ConditionLogic": ""` and include `"ConditionIsCustom": false` on every X-Plane dataref condition.