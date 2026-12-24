# Honeycomb Bravo Profiles (`X-Plane 12`)

This repository tracks Honeycomb Bravo Throttle Quadrant (`AFC_Bridge`) JSON profiles and query tooling for X-Plane 12.

## Workflow & Conventions
- **Skill contract:** Follow `skills/xplane12-honeycomb-bravo-json/SKILL.md` and `skills/xplane12-honeycomb-bravo-json/references/` when creating or editing `Data` and `LEDs` JSON entries.
- **Empirical dataref verification:** Always use typed JSONL snapshots from `xp-query.py` (`name`, `value_type`, `id`, `value`, `len`; optional `--copy` from VS Code). Never infer `int` vs. `float` from `0` vs. `0.0` or array length.
- **Profile naming & autoloading:** Match JSON profile names to the loaded `.acf` filename; keep the default profile untouched.
- **`.prf` vs. JSON split:** Keep axes, trim/gear/flap/brake controls, and direct one-to-one commands in X-Plane `.prf` profiles; reserve JSON for rotary conditioning, `INT:` variables, `PressEvent`/`ReleaseEvent` logic, and `LEDs`.
- **Diffs & reloads:** Keep edits localized to small reviewable JSON snippets and reload via `AFC_Bridge.Reload`.