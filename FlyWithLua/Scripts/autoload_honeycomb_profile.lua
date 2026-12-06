local log_prefix = "[Honeycomb Profile Helper] "
local default_profile_name = "Default_Throttle"

local stem = (AIRCRAFT_FILENAME or ""):match("^(.+)%.[Aa][Cc][Ff]$") or (AIRCRAFT_FILENAME or "")
local profile_dir = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/honeycomb_profiles/"
local target_profile = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/win_x64/BFC_Throttle_Config.json"

local aircraft_profile = profile_dir .. stem .. ".json"
local default_profile  = profile_dir .. default_profile_name .. ".json"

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

HoneycombProfileHelper = {}

function HoneycombProfileHelper.activate_aircraft_profile()
  local active_profile = nil
  local active_name    = nil
  local fallback_used  = false

  if file_exists(aircraft_profile) then
    active_profile = aircraft_profile
    active_name    = stem .. ".json"
    logMsg(log_prefix .. "Selected profile: " .. active_profile)
  elseif file_exists(default_profile) then
    active_profile = default_profile
    active_name    = default_profile_name .. ".json"
    fallback_used  = true
    logMsg(string.format("%s%s.json not found; using %s", log_prefix, stem, active_name))
  else
    local msg = string.format("No %s.json or %s.json found; nothing set up", stem, default_profile_name)
    logMsg(log_prefix .. msg)
    set_notice(msg, nil)
    return
  end

  local ok, err = copy_file(active_profile, target_profile)
  if ok then
    logMsg(log_prefix .. "Copied active profile to: " .. target_profile)
    if fallback_used then
      set_notice(string.format("%s.json not found; activated %s", stem, active_name), 12)
    else
      set_notice(string.format("Activated %s", active_name), 6)
    end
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
