# dotfiles

My personal dotfiles for Arch Linux with Hyprland, managed with
[GNU Stow](https://www.gnu.org/software/stow/). This is the `arch` branch; the
other branches hold older setups (Omarchy, Ubuntu, a desktop) and share no
history with it.

Each top-level folder is a Stow package. Its contents sit at the path they
should have relative to `~`, and Stow links them into place, so the repo is the
live config: editing `~/.zshrc` edits `zsh/.zshrc`.

## Install

The repo must live at `~/.dotfiles`. Stow links into the parent of the folder
it runs from.

```zsh
sudo pacman -S stow
git clone -b arch git@github.com:brian-brow/dotfiles ~/.dotfiles
cd ~/.dotfiles
stow -n -v zsh   # dry run: shows the links it would make
stow -v zsh      # link one package
```

Stow never overwrites. If a real file already sits where a link would go, it
reports a conflict and changes nothing: move or delete that file, then stow again.

## Packages

| Package | Links | Note |
|---|---|---|
| `zsh` | `~/.zshrc` | |
| `git` | `~/.config/git` | |
| `ghostty` | `~/.config/ghostty` | |
| `starship` | `~/.config/starship.toml` | |
| `mise` | `~/.config/mise` | Global tool list for mise |
| `nvim` | `~/.config/nvim` | LazyVim |
| `btop` | `~/.config/btop` | |
| `hypr` | `~/.config/hypr` | Lua config; `hyprland.lua` loads `conf/*.lua` |
| `quickshell` | `~/.config/quickshell` | The bar; started by `qs -n` from Hyprland's autostart |
| `herdr` | `~/.config/herdr/config.toml` | Single file: the rest of the folder is logs, sockets and sessions |
| `herdr-app` | `settings.json`, `keys.json`, `AGENTS.local.md`, `themes/aether.json`, `mods/prefix` in `~/.config/herdr-app/` | Single files: the rest is installed mods and app state |
| `bin` | `~/bin` | Personal scripts. On PATH ahead of `~/.local/bin`, which belongs to installers |
| `uwsm` | `~/.config/uwsm` | `env.d/10-path` gives desktop-launched programs the same PATH as the shell |
| `pacman` | `~/.config/pacman` | Per-user `makepkg.conf`: no separate `-debug` packages for AUR builds |

`.packages/` is not a Stow package. It holds the explicitly installed packages,
`pacman.txt` from the repos and `aur.txt` from the AUR, which `up` rewrites on
every run. mise's tools are listed in `mise/.config/mise/config.toml`. Being
hidden keeps `.packages/` out of `stow */`.

## Adding a config

Move the live folder into a new package at the same path relative to `~`, then
stow it. Run it as one line: a running program can recreate a default config in
the moment its folder is missing, and Stow then refuses to link over it.

```zsh
cd ~/.dotfiles
mkdir -p foo/.config && mv ~/.config/foo foo/.config/ && stow -v foo
```

For a folder that's mostly app state, move only the files you own. The real
folder stays and Stow links each file into it, as `herdr` and `herdr-app` do.
