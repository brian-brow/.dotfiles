-- Gaps, borders, decoration, layouts, misc behavior, plugin settings

local active_border   = "rgb(5b88a5)"
local inactive_border = "rgba(595959aa)"

hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 3,
    border_size = 1,
    col = { active_border = active_border, inactive_border = inactive_border },
    resize_on_border = true,
    extend_border_grab_area = 8,
    hover_icon_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },
  decoration = {
    rounding = 0,
    rounding_power = 2,
    active_opacity = 1.0,
    inactive_opacity = 0.9,
    shadow = {
      enabled = false,
      range = 4,
      render_power = 3,
      color = 0xee1a1a1a,
    },
    blur = { enabled = true, size = 6, passes = 3, vibrancy = 0.1696 },
  },
  group = {
    col = { border_active = active_border, border_inactive = inactive_border },
    groupbar = {
      font_size = 12,
      font_family = "monospace",
      font_weight_active = "ultraheavy",
      font_weight_inactive = "normal",
      indicator_height = 1,
      indicator_gap = 5,
      height = 22,
      gaps_in = 5,
      gaps_out = 0,
      text_color = "rgb(ffffff)",
      text_color_inactive = "rgba(ffffff90)",
      col = { active = "rgba(00000040)", inactive = "rgba(00000020)" },
      gradients = true,
      gradient_rounding = 0,
      gradient_round_only_edges = false,
    },
  },
  dwindle = { preserve_split = true, force_split = 2 },
  master = { new_status = "master" },
  scrolling = { fullscreen_on_one_column = true, column_width = 0.49 },
  layers = { allow_new_top_layers_over_existing_fullscreen = true },
  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
    background_color = "rgb(000000)",
    disable_scale_notification = true,
    focus_on_activate = true,
    anr_missed_pings = 3,
    on_focus_under_fullscreen = 1,
    initial_workspace_tracking = 0,
    vrr = 0,
    allow_session_lock_restore = true,
    bell_sound = hl.get_config("misc.bell_sound") ~= nil and "none" or nil,
  },
  cursor = { hide_on_key_press = true, warp_on_change_workspace = 1 },
  render = { cm_auto_hdr = 0 },
  binds = { hide_special_on_workspace_change = true },
})

if hl.get_config("cursor.hide_at_startup") ~= nil then
  hl.config({ cursor = { hide_at_startup = true } })
end

-- Big Mouse plugin. Applied only once the plugin is loaded (loading it
-- re-applies the config), so there's no error before hyprpm reload.
if hl.get_config("plugin.big_mouse.window_ms") ~= nil then
  hl.config({
    plugin = {
      big_mouse = {
        window_ms = 1000,
        max_scale = 20,
        min_reversals = 4,
        full_reversals = 20,
        spring_stiffness = 300,
      },
    },
  })
end
