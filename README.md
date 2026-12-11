# X-Plane Honeycomb Profile Tools

Automatically selects AFC Bridge Honeycomb profiles for aircraft in X-Plane 12.

## Requirements

- X-Plane 12
- FlyWithLua
- [AFC Bridge](https://flyhoneycomb.com/pages/downloads?) and a Honeycomb throttle
- Python 3, for the optional `xp-query` utility

## Install

Create directory links (not copies) from your X-Plane installation to this repository:

- `<X-Plane>/Resources/plugins/AFC_Bridge/honeycomb_profiles` → `<repo>/honeycomb_profiles`
- `<X-Plane>/Resources/plugins/FlyWithLua/Scripts/xplane-honeycomb-profile-tools` → `<repo>/FlyWithLua/Scripts`

For Windows, run these in Command Prompt, substituting your paths:

```cmd
mklink /J "<X-Plane>\Resources\plugins\AFC_Bridge\honeycomb_profiles" "<repo>\honeycomb_profiles"
mklink /J "<X-Plane>\Resources\plugins\FlyWithLua\Scripts\xplane-honeycomb-profile-tools" "<repo>\FlyWithLua\Scripts"
```

On macOS or Linux, use `ln -s <target> <link>` to create the links.

## Profile selection

When an aircraft loads, the script looks for a profile matching its `.acf` filename. If there is no exact match, it checks the aircraft-to-profile mapping in `autoload_honeycomb_profile.lua`. If neither matches, it uses `Default_Throttle.json`, the default profile from the original AFC Bridge package.

## Query datarefs

With X-Plane running, search dataref names using regular expressions:

```cmd
xp-query "sim/cockpit2/.*throttle"
```

The command prints matching dataref values. In Windows, `xp-query` is added to `PATH` in the VS Code integrated terminal. Python 3 is required.
