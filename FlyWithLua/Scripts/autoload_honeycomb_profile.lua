local log_prefix = "[Honeycomb Profile Autoload] "
local default_profile_name = "Default_Throttle"

local stem = AIRCRAFT_FILENAME:match("^(.+)%.[Aa][Cc][Ff]$") or AIRCRAFT_FILENAME
local profile_dir = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/honeycomb_profiles/"
local target_profile = SYSTEM_DIRECTORY .. "Resources/plugins/AFC_Bridge/win_x64/BFC_Throttle_Config.json"

local aircraft_profile = profile_dir .. stem .. ".json"
local default_profile  = profile_dir .. default_profile_name .. ".json"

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

local active_profile = nil
local status_notice  = nil

if file_exists(aircraft_profile) then
  active_profile = aircraft_profile
  logMsg(log_prefix .. "Selected profile: " .. active_profile)
elseif file_exists(default_profile) then
  active_profile = default_profile
  status_notice = string.format("%s%s.json not found; using %s.json", log_prefix, stem, default_profile_name)
  logMsg(status_notice)
else
  status_notice = string.format("%sNo %s.json or %s.json found; nothing set up", log_prefix, stem, default_profile_name)
  logMsg(status_notice)
end

if active_profile then
  local ok, err = copy_file(active_profile, target_profile)
  if ok then
    logMsg(log_prefix .. "Copied active profile to: " .. target_profile)
  else
    status_notice = log_prefix .. "Copy failed: " .. err
    logMsg(status_notice)
  end
end

if status_notice then
  function draw_honeycomb_notice()
    graphics.set_color(0.08, 0.08, 0.08, 0.78)
    graphics.draw_rectangle(30, SCREEN_HEIGHT - 75, SCREEN_WIDTH - 30, SCREEN_HEIGHT - 35)

    draw_string(45, SCREEN_HEIGHT - 60, status_notice, "yellow")
  end

  do_every_draw("draw_honeycomb_notice()")
end