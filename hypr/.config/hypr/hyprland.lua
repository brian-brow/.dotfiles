-- hyprland.lua: loads each module in conf/.
-- dofile (not require) so `hyprctl reload` re-reads every module; require
-- would cache them and ignore edits until Hyprland restarts.
local src = debug.getinfo(1, "S").source
local dir = (src:sub(1, 1) == "@" and src:sub(2):match("(.*/)"))
  or (os.getenv("HOME") .. "/.config/hypr/")

for _, m in ipairs({
  "env",
  "autostart",
  "monitors",
  "looknfeel",
  "theme?", -- Aether's border colors (symlink); skipped if missing
  "animations",
  "input",
  "workspaces", -- per-monitor workspaces; binds.lua uses it
  "binds",
  "media",
  "rules",
  "tui",
}) do
  local optional = m:sub(-1) == "?"
  local path = dir .. "conf/" .. m:gsub("%?$", "") .. ".lua"
  local f = optional and io.open(path, "r")
  if f then f:close() end
  if not optional or f then
    dofile(path)
  end
end
