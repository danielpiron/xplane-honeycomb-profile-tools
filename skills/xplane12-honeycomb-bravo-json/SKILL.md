---
name: xplane12-honeycomb-bravo-json
description: Edit and configure Honeycomb Bravo Throttle Quadrant JSON profile files for X-Plane 12, including button events, selector knobs, conditions, and ByteIndex/BitIndex LED mappings, while coordinating cleanly with X-Plane's built-in joystick (.prf) bindings and aircraft (.acf) / profile autoloaders. Use when creating, updating, or troubleshooting Honeycomb Bravo JSON profiles for X-Plane 12 aircraft, datarefs, commands, or .prf vs. JSON binding splits.
---

# xplane12-honeycomb-bravo-json

Edit Honeycomb Bravo Throttle Quadrant (`AFC_Bridge`) JSON profiles for X-Plane 12 cleanly, manually, and empirically, following the `Default_Throttle.json` schema contract and practical flight-deck workflow discipline.

## Reference Files

  * `references/afc_bridge_schema.md` — Authoritative root-to-leaf `AFC_Bridge` JSON schema locked to `Default_Throttle.json` (`Version`, `SaveName`, `Data`, `LEDs`, `ConfiguratorSettings`), 0-indexed rules (`ButtonNumber`, `ByteIndex`, `BitIndex`), `Variables` vs. `Conditions` execution semantics, and normalization rules. **Read this before writing, editing, or auditing any profile JSON snippet.**
  * `references/bravo_json_hardware_mapping.md` — Standard Honeycomb Bravo LED matrix (`ByteIndex` / `BitIndex`, 0-indexed) and `ButtonNumber` (0-indexed, `0`–`47`) reference. Use this table plus the target `.json` file to establish hardware coordinates; treat live simulator datarefs/commands as authoritative for aircraft behavior and values.

## When to Use

  * Creating or modifying an X-Plane 12 Honeycomb Bravo JSON profile (`Data` and `LEDs` sections) for any specific aircraft.
  * Mapping or fixing `LEDs` entries (`ByteIndex`, `BitIndex`, `ConditionLogic`, `Conditions`) or pushbutton/selector-knob events (`PressEvent`, `ReleaseEvent`).
  * Translating aircraft datarefs, commands, array elements, selector/mode knob positions, or multi-condition logic (`AND` / `OR`) into profile JSON snippets.
  * Deciding between X-Plane `.prf` joystick bindings and Bravo `AFC_Bridge` JSON profiles, resolving button/release/autoload conflicts, or evaluating `.acf`-keyed vs. `.prf`-keyed autoloaders.

## Core Principles & Workflow

1.  **Separate X-Plane `.prf` and Bravo JSON (`AFC_Bridge`) responsibilities cleanly:**
      * **X-Plane joystick (`.prf`):** Keep straightforward axes, trim/gear/flap/brake controls, and direct one-to-one commands in X-Plane's built-in bindings (`Output/preferences/control profiles/`).
      * **Bravo JSON (`AFC_Bridge`):** Use JSON profiles for rotary selector (`ALT`, `VS`, `HDG`, `CRS`, `IAS`) + `INCR`/`DECR` conditioning, `INT:` variables, `PressEvent`/`ReleaseEvent` logic tied to Bravo hardware/datarefs, and `ByteIndex`/`BitIndex` annunciator LEDs.
      * **Prevent conflicts:** Never assign active conflicting commands to the same physical input in both `.prf` and JSON; set duplicate `.prf` slots to `Do nothing` (`sim/none/none`) when JSON owns the input.
2.  **Default autoloaders to `.acf` filenames:** Match Bravo JSON profiles to the loaded `.acf` filename because `.acf` identifies the actual airframe systems and datarefs, whereas `.prf` files can be shared across aircraft, edited in the UI, or left on a default preset. Only key on `.prf` when deliberately separating setups that share the same `.acf`.
3.  **Design around pilot scan and cockpit workload:**
      * **Signal vs. noise:** Keep annunciator LEDs focused on genuine state or abnormal/system cues that aid pilot scan—avoid lighting annunciators in normal steady-state flight unless the aircraft or workflow specifically calls for it.
      * **Phase-of-flight reliability:** Make high-workload controls (autothrottle/AP modes, altitude/heading/speed selection, reversers/detents, gear/flaps) consistent and predictable so eyes stay outside or on primary flight instruments during departure, approach, and missed approach/go-around.
      * **Airframe fidelity without guessing:** Never assume one aircraft's dataref names, scaling, electrical/brightness gating, array indices, or enum values apply to another aircraft.
4.  **Inspect hardware mapping, schema, and local artifacts before editing:**
      * Read `references/afc_bridge_schema.md` and confirm `ByteIndex` (0-indexed), `BitIndex` (0-indexed), and `ButtonNumber` (0-indexed) in `references/bravo_json_hardware_mapping.md` and the target `.json` file **before** writing any snippet or naming a slot.
      * Treat `Default_Throttle.json` and the target `.json` file as ground truth for exact keys, value types (`"Version": 1`, `"Repeat": 0|3`), nesting, and field presence; never guess a slot from memory or invent a placeholder index when unconfirmed.
      * Inspect existing target JSON entries, aircraft scripts (Lua, XLua, SASL), and relevant `.prf` sections first so you do not create duplicate `(ByteIndex, BitIndex)` or `ButtonNumber` entries.
5.  **Verify empirically with typed `xp-query` snapshots (zero type guessing):**
      * Require typed JSONL records (`name`, `value_type`, `id`, `value`, `len`) from `xp-query.py` (X-Plane 12+ Web API v2+, optional `--copy` from VS Code). Never infer `int` vs. `float` from `0` vs. `0.0` or array length; if `value_type` is missing, treat the type as unknown/unverified.
      * Separate **representation** (`value_type` and `len`, including 0-based colon array bounds `:0`..`:len-1`) from **semantics** (verified via two-state captures across transitions such as off/cold, armed, active/captured, or fault/test).
      * Derive float tolerances or noise floors empirically from live baseline vs. target-state snapshots rather than assuming a hardcoded epsilon.
      * Fall back to aircraft scripts, dataref dumps, or `Log.txt` when live query tools are unavailable, and explicitly mark unverified types/values.
6.  **Apply `Default_Throttle.json` / `AFC_Bridge` schema and execution rules strictly:**
      * Set `"ConditionIsCustom": false` for **all** X-Plane datarefs (both `sim/` and aircraft/add-on datarefs).
      * Set `"ConditionIsCustom": true` (and `"VariableIsCustom": true` when writing) **only** for internal `AFC_Bridge` variables (such as `"INT:FCU_SELECTOR, string"`).
      * Respect `Variables` vs. `Conditions` semantics: top-level `PressEvent[i].Variables` / `ReleaseEvent[i].Variables` runs unconditionally on the event, while entries inside `Conditions` evaluate `Condition` / `ConditionValue` and may pair an action `Variable` / `Value` / `VariableBoundaries`. Leave verified-working `Conditions` action blocks intact unless changing behavior or fixing a bug.
      * Use `"ConditionLogic": ""` for single-condition LED entries and `"AND"` / `"OR"` for multi-condition entries. Maintain valid JSON syntax with no duplicate keys or duplicate `(ByteIndex, BitIndex)` / `ButtonNumber` blocks.
7.  **Keep changes localized and reloads fast:** Return small, reviewable JSON snippets for `git diff`, keep `Default_Throttle.json` untouched, use `.acf`-matching profile names in a Git-tracked project, and reload via `AFC_Bridge.Reload`.

## Gotchas

  * All JSON indices are **0-indexed**: `ButtonNumber` (`0`–`47`), `ByteIndex` (`0`–`4`), `BitIndex` (`0`–`7`), and dataref array slices (`:0`..`:len-1`).
  * Match `Default_Throttle.json` field types exactly: `"Version"` is an integer (`1`), `"Repeat"` is an integer (`0` or `3`), and unused `PressEvent` / `ReleaseEvent` slots are empty arrays (`[]`).
  * For `float` / `float_array` datarefs, inequality operators (`>`, `>=`, `<`, `<=`) and strict equality checks can fail or misfire on subnormal noise or near-target values in `AFC_Bridge`—confirm exact behavior and noise floors from live `xp-query` snapshots rather than guessing a fixed epsilon.
  * Confirm whether a custom symbol is a writable/readable dataref or a command before placing it in `Conditions` or `PressEvent` / `ReleaseEvent`.
  * In X-Plane `.prf` files, all connected HID devices share flat index arrays (`_joy_BUTN_use*`, `_joy_AXIS_use*`) mapped by device ID—confirm which device owns a button index before diagnosing conflicts.