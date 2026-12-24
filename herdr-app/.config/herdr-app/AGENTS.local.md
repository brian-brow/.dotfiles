# Local setup notes

Keys and settings were ported from the herdr TUI (~/.config/herdr/config.toml) on 2026-12-10.
Backups: keys.json.pre-tui-migration, settings.json.pre-tui-migration.

- keys.json has no prefix chords, so `ctrl-a` opens `mods/prefix` (a popup that takes the next key:
  r/R/O rename tab/space/pane, k/K close tab/space, C new space, d close window, ctrl-a sends ctrl-a).
  Edit its BINDINGS table to add prefix keys.
- alt-N = tab N, ctrl-N = space N (swapped from Herdr defaults to match the TUI). alt-arrows resize panes.
- themes/aether.json is a static copy of ~/.config/aether/theme/ghostty.conf (blue-beach). It does NOT
  follow Aether theme changes yet.
