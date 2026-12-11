# X-Plane Honeycomb Profile Tools

Tools for automatically applying Honeycomb throttle profiles in X-Plane 12.

This repository contains:

- a FlyWithLua script that selects a profile for the loaded aircraft;
- ready-to-use AFC Bridge Honeycomb profile JSON files; and
- a small Python utility for searching X-Plane Web API datarefs.

## Included profiles

| Profile | File |
| --- | --- |
| Default throttle | `honeycomb_profiles/Default_Throttle.json` |
| Boeing 737 NG / Zibo-style aircraft | `honeycomb_profiles/B737_NG.json` |
| Cessna Citation X | `honeycomb_profiles/Cessna_CitationX.json` |
| Rotate MD-11 | `honeycomb_profiles/Rotate-MD-11.json` |

## Requirements

- X-Plane 12
- [FlyWithLua NG](https://forums.x-plane.org/index.php?/files/file/82866-flywithlua-ng-next-generation-edition-for-x-plane-12-win-lin-mac/) for the automatic profile loader
- [AFC Bridge](https://afcbridge.com/) with the Honeycomb Bravo throttle
- Python 3 only for `bin/xp-query.py`

## Installation

1. Copy `FlyWithLua/Scripts/autoload_honeycomb_profile.lua` to:

   ```text
   <X-Plane 12>/Resources/plugins/FlyWithLua/Scripts/
   ```

2. Copy the `honeycomb_profiles` directory to:

   ```text
   <X-Plane 12>/Resources/plugins/AFC_Bridge/honeycomb_profiles/
   ```

   The final layout should look like this:

   ```text
   Resources/plugins/AFC_Bridge/
   ├── honeycomb_profiles/
   │   ├── B737_NG.json
   │   ├── Cessna_CitationX.json
   │   ├── Default_Throttle.json
   │   └── Rotate-MD-11.json
   └── win_x64/
       └── BFC_Throttle_Config.json
   ```

3. Start X-Plane and load an aircraft. The script runs automatically when FlyWithLua loads and copies the appropriate profile into `BFC_Throttle_Config.json`.

You can also run it manually from **Plugins > FlyWithLua > FlyWithLua Macros > Honeycomb Helper: Activate Aircraft Profile**.

## Profile selection

The script derives the aircraft filename stem and searches for profiles in this order:

1. An exact profile named after the aircraft `.acf` file.
2. A configured alias, where several aircraft variants share one profile.
3. `Default_Throttle.json`.

For example, `b738.acf` is mapped to `B737_NG.json`. The alias list includes common 737NG stems, while exact matches take precedence over aliases.

To add a profile:

1. Create a Honeycomb AFC Bridge JSON profile.
2. Save it under `honeycomb_profiles` using either:
   - the aircraft filename stem (for example, `Cessna_CitationX.json`), or
   - a descriptive shared profile name.
3. Add an alias in `autoload_honeycomb_profile.lua` if multiple aircraft stems should use the same profile:

   ```lua
   ["your_acf_stem"] = "Your_Profile_Name",
   ```

4. Reload FlyWithLua or start X-Plane again.

## Query X-Plane datarefs

`bin/xp-query.py` searches X-Plane 12's built-in Web API for datarefs matching regular expressions and prints their current values.

X-Plane's Web API must be running. The default endpoint is `http://127.0.0.1:8086/api/v2`.

From Windows, using the provided command wrapper:

```cmd
bin\xp-query.cmd throttle
bin\xp-query.cmd "sim/cockpit2/.*throttle"
```

Or run the Python script directly:

```text
python bin/xp-query.py thrust reverser
```

Use a custom API endpoint when needed:

```text
python bin/xp-query.py --base-url http://127.0.0.1:8086/api/v2 "sim/cockpit2/.*gear"
```

## Troubleshooting

- **No profile is activated:** Check that the script is in the FlyWithLua `Scripts` directory and that the FlyWithLua plugin is enabled.
- **The default profile is always selected:** Confirm the exact aircraft `.acf` stem and add a matching JSON filename or alias.
- **The AFC Bridge profile is not updated:** Verify that `AFC_Bridge/honeycomb_profiles/` and `AFC_Bridge/win_x64/BFC_Throttle_Config.json` exist and are writable.
- **No datarefs are returned:** Confirm X-Plane 12 is running and the Web API is enabled on port `8086`.

## Repository layout

```text
FlyWithLua/Scripts/       FlyWithLua aircraft profile loader
honeycomb_profiles/       AFC Bridge Honeycomb profile JSON files
bin/                      X-Plane Web API dataref query utility
```
