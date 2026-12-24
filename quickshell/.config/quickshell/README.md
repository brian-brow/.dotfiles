# Quickshell Config

My Quickshell setup: an easy to use, modular, simple and well designed shell inspired by Omarchy. Modular means components are built on shared building blocks, so new features come with minimal overhead. When I need a component, I adapt it onto the same base rather than plugging it in.

## Bar

The main feature of this setup is the bar, based on the Omarchy bar. It works horizontally or vertically on any edge, and hosts bar items, popouts and a shared tooltip.

## Color

Colors come from Aether's `~/.config/aether/theme/colors.toml`, read live, so applying a theme in Aether recolors the shell. Components use roles, not raw colors:

- **bar**: background, text, active
- **tooltip**: background, text, border
- **popups**: background, text, border

## Widgets

- **Clock**: one format.
- **Workspaces**
