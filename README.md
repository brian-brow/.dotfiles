# Raspberry Pi dotfiles

The `raspberry-pi` branch is for the 64-bit Debian Raspberry Pi 4. It branches
from `arch` and keeps its GNU Stow layout, zsh bindings and history, and
Starship prompt. There are no desktop packages or system upgrade scripts here.

## Setup

One-time Debian prerequisites (run from an account with sudo, if missing):

```sh
sudo apt install git curl ca-certificates stow zsh build-essential unzip
```

Then run as the account getting the dotfiles, **not** with sudo:

```sh
git clone -b raspberry-pi git@github.com:brian-brow/dotfiles ~/.dotfiles
cd ~/.dotfiles
./install --dry-run
./install
exec zsh -l
```

If you already have a checkout on another branch, keep it in place and use a
separate worktree for `raspberry-pi`. The installer links into the home of the
account running it, regardless of the worktree directory. The dry run only
previews Stow's links. If it reports a conflict, back up the named
file yourself and rerun; the installer doesn't adopt or overwrite files.
`./install` verifies the pinned ARM64 mise binary, installs the tools from the
mise lockfile, and links the packages. It does not change your login shell.
Use a Nerd Font in your **local terminal** for the Git and file icons over SSH.

| Package | Purpose |
| --- | --- |
| `zsh`, `starship` | Arch shell feel, history search and transient prompt; leave SSH agent selection to the session |
| `mise` | Pinned Node, Pi coding agent, Neovim and CLI tools, with an ARM64 lockfile |
| `nvim` | Tokyonight LazyVim, file picker, Git tools, and SSH clipboard via OSC 52 |
| `bin`, `btop` | `up` and the btop config (if btop is installed) |

## Maintenance

`up` reapplies the pinned user environment; it doesn't upgrade system packages
or silently advance tool versions. To upgrade intentionally, edit
`mise/.config/mise/config.toml`, regenerate the global lock with
`mise lock --global -p linux-arm64`, review the changes, then run `up`.

On first launch Neovim fetches its locked plugins. Open `:Lazy` to inspect the
plugins or run `:Lazy restore` to return them to the tracked revisions. Parser
and language-server downloads are managed separately by the editor; some
optional language tools may not have upstream ARM64 binaries. SSH clipboard
copy requires an OSC 52-capable client terminal; paste with your terminal's
normal paste shortcut if clipboard reads aren't supported.

The new `pi` binary is managed by mise. The existing harness launcher and its
state under `~/.pi` are not removed or moved.
