-- Keybindings. altwin:swap_alt_win is on, so SUPER is the physical Alt key.
-- Media and brightness keys are in media.lua.

local mainMod     = "SUPER"
local terminal    = "ghostty"
local browser     = "helium-browser"
local fileManager = os.getenv("HOME") .. "/.local/bin/strata"
local menu        = "qs ipc call launcher toggle"
local power       = "qs ipc call powerMenu toggle"
local home        = os.getenv("HOME")
local wallpaper   = "qs ipc call wallpaper toggle"

local function key(k) return mainMod .. " + " .. k end

-- Apps
hl.bind(key("RETURN"),     hl.dsp.exec_cmd(terminal))
hl.bind(key("F"),          hl.dsp.exec_cmd(browser))
hl.bind(key("D"),          hl.dsp.exec_cmd("vesktop"))
hl.bind(key("E"),          hl.dsp.exec_cmd(fileManager))
hl.bind(key("A"),          hl.dsp.exec_cmd(menu))
hl.bind(key("W"),          hl.dsp.exec_cmd(wallpaper))

-- TUI
hl.bind(key("N"),          function() tui_toggle("wifi", "nmtui") end)
hl.bind(key("B"),          function() tui_toggle("bluetooth", "bluetui") end)
hl.bind(key("M"),          function() tui_toggle("monitor", "btop") end)
hl.bind(key("O"),          function() tui_toggle("audio", "wiremix -v output") end)

-- Session
-- hl.bind(key("M"), hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Windows
hl.bind(key("T"),          hl.dsp.window.close())
hl.bind(key("C"),          hl.dsp.window.close())
hl.bind(key("V"),          hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("SHIFT + F"),  hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(key("CTRL + F"),   hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(key("P"),          hl.dsp.exec_cmd(power))
hl.bind(key("CTRL + L"),   hl.dsp.exec_cmd("hyprlock"))
hl.bind(key("down"),       hl.dsp.layout("togglesplit"))

for k, dir in pairs({ H = "l", J = "d", K = "u", L = "r" }) do
  hl.bind(key(k),             hl.dsp.focus({ direction = dir }))
  hl.bind(key("SHIFT + " .. k), hl.dsp.window.swap({ direction = dir }))
end

hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Workspaces: slots 1-10 on the focused monitor (see workspaces.lua)
for i = 1, 10 do
  local k = i % 10 -- 10 maps to key 0
  hl.bind(key(k),               workspaces.focus(i))
  hl.bind(key("SHIFT + " .. k), workspaces.move_window(i))
end

hl.bind(key("S"),          hl.dsp.workspace.toggle_special("magic"))
hl.bind(key("SHIFT + S"),  hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))
hl.bind("mouse_right",     hl.dsp.focus({ workspace = "m+1" }))
hl.bind("mouse_left",      hl.dsp.focus({ workspace = "m-1" }))

-- Screenshots (~/bin/screenshot): clipboard + ~/Pictures/Screenshots
hl.bind("PRINT",           hl.dsp.exec_cmd(home .. "/bin/screenshot"))
hl.bind("SHIFT + PRINT",   hl.dsp.exec_cmd(home .. "/bin/screenshot output"))
