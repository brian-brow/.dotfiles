-- Window and layer rules

-- Ignore apps asking to maximize themselves
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })

-- Fix XWayland drag ghosts
hl.window_rule({
  name = "fix-xwayland-drags",
  match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
  no_focus = true,
})

-- hyprland-run dialog
hl.window_rule({ name = "move-hyprland-run", match = { class = "hyprland-run" }, move = "20 monitor_h-120", float = true })

-- Per-terminal touchpad scroll speed
hl.window_rule({ match = { class = "(Alacritty|kitty|foot)" }, scroll_touchpad = 1.5 })
hl.window_rule({ match = { class = "com.mitchellh.ghostty" }, scroll_touchpad = 0.2 })

-- Terminals: tagged, slightly transparent
hl.window_rule({ match = { class = "(Alacritty|kitty|com.mitchellh.ghostty|foot|org\\.codeberg\\.dnkl\\.foot|wezterm)" }, tag = "+terminal" })
hl.window_rule({ match = { tag = "terminal" }, opacity = "0.985 0.96" })
hl.window_rule({ match = { class = "(kitty|firefox|org.qutebrowser.qutebrowser)" }, opacity = "0.95 0.95" })

-- Dialogs and small utilities float, centered, at a sane size
hl.window_rule({ match = { class = "(org.gnome.NautilusPreviewer|org.gnome.Papers|About|xdg-desktop-portal-gtk)" }, tag = "+floating-window" })
hl.window_rule({ match = { class = "^tui\\..+$" }, tag = "+floating-window" }) -- TUIs opened by tui_toggle (class tui.<name>)
hl.window_rule({
  match = {
    class = "(sublime_text|DesktopEditors|org.gnome.Nautilus)",
    title = "^(Open.*Files?|Open [F|f]older.*|Save.*Files?|Save.*As|Save|All Files|.*wants to [open|save].*|[C|c]hoose.*)",
  },
  tag = "+floating-window",
})
hl.window_rule({ match = { tag = "floating-window" }, float = true, center = true, size = { 875, 600 } })
hl.window_rule({ match = { tag = "noidle" }, idle_inhibit = "always" })

-- Browsers
hl.window_rule({ match = { class = "([fF]irefox|zen|librewolf)" }, tag = "+firefox-based-browser" })
hl.window_rule({ match = { class = "(chromium|[Cc]hromium-browser|[Gg]oogle-chrome.*|[Bb]rave-browser|[Mm]icrosoft-edge.*)" }, tag = "+chromium-based-browser" })
hl.window_rule({ match = { tag = "chromium-based-browser" }, tile = true })
hl.window_rule({ match = { title = ".*is sharing.*" }, workspace = "special silent" })
hl.window_rule({ match = { class = "zen" }, idle_inhibit = "fullscreen" })

-- Picture-in-picture: floating, pinned, top right
hl.window_rule({ match = { title = "(Picture.?in.?[Pp]icture)" }, tag = "+pip" })
hl.window_rule({
  match = { tag = "pip" },
  float = true,
  pin = true,
  size = { 600, 338 },
  keep_aspect_ratio = true,
  border_size = 0,
  move = { "(monitor_w-window_w-40)", "(monitor_h*0.04)" },
})

-- Steam
hl.window_rule({ match = { class = "steam" }, float = true, idle_inhibit = "fullscreen" })
hl.window_rule({ match = { class = "steam", title = "^Steam$" }, tile = true })
hl.window_rule({ match = { class = "steam", title = "Friends List" }, size = { 460, 800 } })
hl.window_rule({ match = { class = "^steam_app_\\d+$" }, float = true })
