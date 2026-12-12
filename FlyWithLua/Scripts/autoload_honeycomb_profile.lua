local log_prefix = "[Honeycomb Profile Helper] "
local default_profile_name = "Default_Throttle"

local profile_dir = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/honeycomb_profiles/"
local target_profile = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/win_x64/BFC_Throttle_Config.json"

-- Maps lowercase .acf stem -> target profile stem (without .json)
local acf_stem_aliases = {
  -- Zibo
  ["b738"]         = "B737_NG",
  ["b738_4k"]      = "B737_NG",
  ["737_9eng"]     = "B737_NG",

  -- LevelUp
  ["737_60ng"]     = "B737_NG",
  ["737_70ng"]     = "B737_NG",
  ["737_80ng"]     = "B737_NG",
  ["737_90ng"]     = "B737_NG",

  -- FlightFactor 757
  ["757-200_xp11"] = "FF757",
  ["757-200_xp12"] = "FF757",
  ["757-300_xp11"] = "FF757",
  ["757-300_xp12"] = "FF757",
  ["757-c32_xp11"] = "FF757",
  ["757-c32_xp12"] = "FF757",
  ["757-rf_xp11"]  = "FF757",
  ["757-rf_xp12"]  = "FF757",
}

local status_notice = nil
local notice_until  = nil

local function set_notice(msg, duration_sec)
  status_notice = msg
  notice_until  = duration_sec and (os.time() + duration_sec) or nil
end

local function file_exists(path)
  local f = io.open(path, "r")
  if f then
    f:close()
    return true
  end
  return false
end

-- Pure Lua binary read/write; does not invoke OS copy commands or shells
local function copy_file(src, dst)
  local in_f = io.open(src, "rb")
  if not in_f then
    return false, "failed to open source for reading"
  end
  local data = in_f:read("*a")
  in_f:close()

  local out_f = io.open(dst, "wb")
  if not out_f then
    return false, "failed to open destination for writing (file locked or read-only?)"
  end
  out_f:write(data or "")
  out_f:close()
  return true
end

local function resolve_profile_candidates(acf_stem)
  local candidates = {}

  if acf_stem ~= "" then
    table.insert(candidates, {
      path  = profile_dir .. acf_stem .. ".json",
      label = acf_stem .. ".json",
      tier  = "acf",
    })

    local alias_key = acf_stem_aliases[acf_stem:lower()]
    if alias_key and alias_key ~= "" then
      table.insert(candidates, {
        path  = profile_dir .. alias_key .. ".json",
        label = alias_key .. ".json",
        tier  = "alias",
      })
    end
  end

  table.insert(candidates, {
    path  = profile_dir .. default_profile_name .. ".json",
    label = default_profile_name .. ".json",
    tier  = "default",
  })

  return candidates
end

HoneycombProfileHelper = {}

function HoneycombProfileHelper.activate_aircraft_profile()
  local acf_stem = (AIRCRAFT_FILENAME or ""):match("^(.+)%.[Aa][Cc][Ff]$") or (AIRCRAFT_FILENAME or "")
  local candidates = resolve_profile_candidates(acf_stem)
  local chosen = nil

  for _, c in ipairs(candidates) do
    if file_exists(c.path) then
      chosen = c
      break
    end
  end

  if not chosen then
    local msg = string.format("No matching profile found for %s; nothing set up", acf_stem)
    logMsg(log_prefix .. msg)
    set_notice(msg, nil)
    return
  end

  local ok, err = copy_file(chosen.path, target_profile)
  if ok then
    logMsg(log_prefix .. string.format("Activated [%s] %s -> %s", chosen.tier, chosen.label, target_profile))
    set_notice(string.format("Activated %s (%s)", chosen.label, chosen.tier), chosen.tier == "acf" and 6 or 10)
  else
    local msg = "Copy failed: " .. err
    logMsg(log_prefix .. msg)
    set_notice(msg, nil)
  end
end

function HoneycombProfileHelper.draw_notice()
  if not status_notice then
    return
  end
  if notice_until and os.time() > notice_until then
    status_notice = nil
    notice_until  = nil
    return
  end

  bubble(30, SCREEN_HEIGHT - 120, "Honeycomb Profile Helper", status_notice)
end

do_every_draw("HoneycombProfileHelper.draw_notice()")
add_macro("Honeycomb Helper: Activate Aircraft Profile", "HoneycombProfileHelper.activate_aircraft_profile()")

HoneycombProfileHelper.activate_aircraft_profile()