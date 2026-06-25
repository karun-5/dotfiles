#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# Dotfiles bootstrap script.
# Idempotent: safe to re-run. Works on Arch (and Arch derivatives).
# Use --no-stow / --no-packages / --no-systemd to skip stages.
# ---------------------------------------------------------------------------
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"
SKIP_STOW=0
SKIP_PACKAGES=0
SKIP_SYSTEMD=0
SKIP_FIXES=0
SKIP_BUILD=0

for arg in "$@"; do
    case "$arg" in
        --no-stow)     SKIP_STOW=1 ;;
        --no-packages) SKIP_PACKAGES=1 ;;
        --no-systemd)  SKIP_SYSTEMD=1 ;;
        --no-fixes)    SKIP_FIXES=1 ;;
        --no-build)    SKIP_BUILD=1 ;;
        -h|--help)
            cat <<EOF
Usage: ./bootstrap.sh [options]

  --no-stow      skip 'stow */' step
  --no-packages  skip package installation
  --no-systemd   skip enabling systemd user services
  --no-fixes     skip distro fixes (zathura --fork, etc.)
  --no-build     skip compiling cwallpaper / hypr_tabs
  -h, --help     show this help
EOF
            exit 0
            ;;
    esac
done

# ----- helpers ---------------------------------------------------------------
log()  { printf '\033[1;36m[bootstrap]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[bootstrap]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[bootstrap]\033[0m %s\n' "$*" >&2; exit 1; }

command -v stow >/dev/null 2>&1 || die "GNU stow is required (apt: stow / pacman: stow)."

# ----- stage 1: detect distro & install packages -----------------------------
if [ "$SKIP_PACKAGES" -eq 0 ]; then
    log "Stage 1/5: installing packages"
    if   command -v pacman >/dev/null 2>&1; then
        # Arch / Manjaro / Endeavour
        PKGS=()
        read -r -a PKGS < <(awk '{print $1}' "$DOTFILES_DIR/dotfile_packages.txt")
        sudo pacman -S --needed --noconfirm "${PKGS[@]}"
    elif command -v apt >/dev/null 2>&1; then
        warn "apt detected. dotfile_packages.txt is Arch-oriented."
        warn "You will need to map package names manually for Debian/Ubuntu."
    else
        warn "Unknown package manager. Skipping."
    fi
else
    log "Stage 1/5: skipped (--no-packages)"
fi

# ----- stage 2: stow ---------------------------------------------------------
if [ "$SKIP_STOW" -eq 0 ]; then
    log "Stage 2/5: stowing dotfiles into \$HOME"
    cd "$DOTFILES_DIR"
    for pkg in */; do
        [ "$pkg" = "scripts/" ] && continue  # stowed manually below
        stow --restow --no-folding -t "$HOME_DIR" "$pkg"
    done
    # Stow scripts/ so cwallpaper sources land in ~/.config/scripts/
    stow --restow --no-folding -t "$HOME_DIR" scripts
else
    log "Stage 2/5: skipped (--no-stow)"
fi

# ----- stage 3: distro fixes -------------------------------------------------
if [ "$SKIP_FIXES" -eq 0 ]; then
    log "Stage 3/5: applying distro fixes"

    # Zathura: --fork so it doesn't block the terminal when launched via xdg-open
    ZATHURA_DESKTOP="$HOME_DIR/.local/share/applications/org.pwmt.zathura.desktop"
    if [ -f /usr/share/applications/org.pwmt.zathura.desktop ] \
       || command -v zathura >/dev/null 2>&1; then
        mkdir -p "$(dirname "$ZATHURA_DESKTOP")"
        SRC=""
        for candidate in \
            /usr/share/applications/org.pwmt.zathura.desktop \
            /usr/local/share/applications/org.pwmt.zathura.desktop; do
            [ -f "$candidate" ] && SRC="$candidate" && break
        done
        if [ -n "$SRC" ]; then
            if [ ! -f "$ZATHURA_DESKTOP" ] || ! grep -q -- "--fork" "$ZATHURA_DESKTOP"; then
                sed 's|Exec=zathura %U|Exec=zathura --fork %U|' "$SRC" > "$ZATHURA_DESKTOP"
                log "  patched $ZATHURA_DESKTOP (zathura --fork)"
            fi
        fi
    fi

    # Ensure $HOME/.local/bin is on PATH for the user (common cause of "command not found")
    case ":$PATH:" in
        *":$HOME_DIR/.local/bin:"*) ;;
        *) warn "  add 'export PATH=\"\$HOME/.local/bin:\$PATH\"' to your shell rc" ;;
    esac
else
    log "Stage 3/5: skipped (--no-fixes)"
fi

# ----- stage 4: compile C sources -------------------------------------------
if [ "$SKIP_BUILD" -eq 0 ]; then
    log "Stage 4/5: compiling local C programs"

    BIN_DIR="$HOME_DIR/.local/bin"
    mkdir -p "$BIN_DIR"

    # cwallpaper
    SRC_DIR="$HOME_DIR/.config/scripts/wallpaper/cwallpaper"
    if [ -d "$SRC_DIR" ]; then
        log "  building cwallpaper"
        ( cd "$SRC_DIR" && make clean && make )
        if [ -x "$SRC_DIR/wallpaper_changer" ]; then
            ln -sf "$SRC_DIR/wallpaper_changer" "$BIN_DIR/wallpaper_changer"
            log "  installed: $BIN_DIR/wallpaper_changer -> $SRC_DIR/wallpaper_changer"
        else
            warn "  cwallpaper build did not produce wallpaper_changer"
        fi
    fi

    # hypr_tabs (waybar custom module)
    TABS_C="$HOME_DIR/.config/waybar/scripts/hypr_tabs.c"
    TABS_BIN="$HOME_DIR/.config/waybar/scripts/hypr_tabs"
    if [ -f "$TABS_C" ] && [ ! -x "$TABS_BIN" ]; then
        log "  building hypr_tabs (optional, faster than .sh version)"
        if command -v gcc >/dev/null 2>&1 && pkg-config --exists json-c 2>/dev/null; then
            gcc "$TABS_C" -o "$TABS_BIN" $(pkg-config --cflags --libs json-c) \
                && log "  built: $TABS_BIN" \
                || warn "  hypr_tabs build failed; falling back to hypr-tabs.sh"
        else
            warn "  gcc or json-c dev headers missing; skipping hypr_tabs build"
        fi
    fi
else
    log "Stage 4/5: skipped (--no-build)"
fi

# ----- stage 5: systemd user services ---------------------------------------
if [ "$SKIP_SYSTEMD" -eq 0 ]; then
    log "Stage 5/5: enabling systemd user services"
    if command -v systemctl >/dev/null 2>&1; then
        # Allow running systemd user services even when lingering is off
        if ! loginctl show-user "$USER" 2>/dev/null | grep -q '^Linger=yes'; then
            warn "  user $USER is not 'lingering'. If your session ends,"
            warn "  user services stop. Enable with: sudo loginctl enable-linger $USER"
        fi
        mkdir -p "$HOME_DIR/.config/systemd/user"
        # stow already created the symlinks; reload and enable
        systemctl --user daemon-reload
        systemctl --user enable --now awww.daemon.service   || warn "  could not enable awww.daemon.service"
        systemctl --user enable --now wallpaper-daemon.service || warn "  could not enable wallpaper-daemon.service"
    else
        warn "  systemctl not available; skipping user services"
    fi
else
    log "Stage 5/5: skipped (--no-systemd)"
fi

cat <<EOF

\033[1;32m[bootstrap] done.\033[0m

Next steps:
  1. Log out and back in (or reboot) for Hyprland + services to start.
  2. Place wallpapers in:  $HOME/Pictures/wallpapers/
  3. Edit:                 $HOME/.config/hypr/hyprpaper.conf
  4. For p10k prompt:      p10k configure
EOF