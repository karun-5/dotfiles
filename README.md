# Dotfiles

Personal dotfiles for an Arch + Hyprland + Tokyo-Night setup, managed with GNU Stow.
Designed to be portable: bootstrap installs only the packages actually needed
by these configs and is idempotent.

## Repo layout

Each top-level directory is a [stow](https://www.gnu.org/software/stow/) package.
Running `stow <package>` symlinks its contents into `$HOME` mirroring the
folder structure inside the package.

| Package     | Stows to                          | What it is |
|-------------|-----------------------------------|------------|
| `bash/`     | `~/.bashrc`                       | Bash config (only used if `zsh` is unavailable) |
| `kitty/`    | `~/.config/kitty/`                | Kitty terminal + Tokyo Night theme |
| `nvim/`     | `~/.config/nvim/`                 | Neovim setup (lazy.nvim + LSP + Tokyo Night) |
| `hypr/`     | `~/.config/hypr/`                 | Hyprland WM, hyprpaper, keybindings, scripts |
| `wofi/`     | `~/.config/wofi/`                 | App launcher style + config |
| `waybar/`   | `~/.config/waybar/`               | Status bar (cyber/neon style) |
| `starship/` | `~/.config/starship.toml`         | Shell prompt |
| `zsh/`      | `~/.zshrc`                        | zsh + oh-my-zsh + powerlevel10k |
| `shell/`    | `~/.config/shell/`                | Shared shell functions sourced by zsh & bash |
| `systemd/`  | `~/.config/systemd/user/`         | User services: `awww.daemon`, `wallpaper-daemon` |
| `scripts/`  | `~/.config/scripts/`              | Source tree for the `cwallpaper` C program (built by bootstrap) |
| `xdg/`      | `~/.config/mimeapps.list`         | Default app for PDFs (zathura) |

`bootstrap.sh` lives at the repo root and is not stowed.

## Quick start (fresh Arch install)

```bash
git clone https://github.com/karun-5/dotfiles ~/dotfiles
cd ~/dotfiles
./bootstrap.sh
```

This will, in order:

1. Install packages from `dotfile_packages.txt` via `pacman`.
2. `stow` every package into `$HOME`.
3. Apply distro fixes (e.g. zathura `--fork`).
4. Compile the bundled C programs (`cwallpaper`, optional `hypr_tabs`).
5. Enable the systemd user services (`awww.daemon`, `wallpaper-daemon`).

Flags:

```text
--no-stow      skip 'stow */' step
--no-packages  skip package installation
--no-systemd   skip enabling systemd user services
--no-fixes     skip distro fixes
--no-build     skip compiling C sources
-h, --help     show help
```

## Manual stow

```bash
# install a subset
stow hypr nvim kitty

# install everything
stow */

# remove a package's symlinks
stow -D hypr

# restow after edits
stow -R hypr
```

## Notable config locations (post-stow)

```text
~/.config/hypr/hyprland.conf          # WM keybindings + autostart
~/.config/hypr/hyprpaper.conf         # wallpaper (template — edit after bootstrap)
~/.config/waybar/config.jsonc         # bar modules
~/.config/waybar/style.css            # neon / cyberpunk CSS
~/.config/waybar/scripts/hypr-tabs.sh # default tab script (shell)
~/.config/waybar/scripts/hypr_tabs.c  # faster C version (compiled by bootstrap)
~/.config/scripts/wallpaper/cwallpaper/ # C wallpaper cycler source
~/.config/systemd/user/wallpaper-daemon.service
~/.config/systemd/user/awww.daemon.service
~/.local/bin/wallpaper_changer        # built from cwallpaper, symlinked by bootstrap
```

## Per-package scripts

### `hypr/scripts/toggle_waybar.sh`

Toggles waybar on/off. Bound to `SUPER + H`.

### `waybar/scripts/hypr-tabs.sh`

Streams the active workspace's open window titles as Pango markup.
Listens to Hyprland's IPC socket for `openwindow`/`closewindow`/`workspace` events.

### `waybar/scripts/hypr_tabs.c`

Faster (libjson-c) version of `hypr-tabs.sh` with the same output format.
`bootstrap.sh` compiles it automatically if `gcc` and `json-c` are installed.

### `scripts/.../cwallpaper/`

Small C wallpaper cycler. Builds into `wallpaper_changer`, symlinked to
`~/.local/bin/` by `bootstrap.sh`. The systemd `wallpaper-daemon.service`
runs it. Configure by editing `~/.config/scripts/wallpaper/cwallpaper/config/default.conf`
(the `dir=` line, supports `$HOME`).

### `shell/functions.sh`

Shared helpers sourced by both `~/.zshrc` and `~/.bashrc`.

## Wallpaper backends

These dotfiles support three backends in order of preference: `awww`, `swww`,
`hyprpaper`. At least one must be installed (listed in `dotfile_packages.txt`).
Drop wallpapers into `~/Pictures/wallpapers/`.

## Distro support

Tested on Arch. The bootstrap also detects `apt` and prints a warning,
but package names in `dotfile_packages.txt` are Arch-style.

## Files NOT to edit

- `pkglist.txt` — personal full-system snapshot, regenerated with
  `pacman -Qqe > pkglist.txt`.
- `dotfile_packages.txt` — minimal install set; edit when adding a new
  dependency that a config references.

## License

MIT — see [`LICENSE`](LICENSE).
