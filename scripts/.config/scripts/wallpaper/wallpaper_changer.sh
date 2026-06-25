#!/bin/bash
# Random wallpaper cycler.
# Backends (in order of preference): awww, swww, hyprpaper.
# Drop your wallpapers in $WALL_DIR and this script will pick a new one
# every $INTERVAL seconds (never repeats the previous one).

set -euo pipefail

# --- config ---
WALL_DIR="${WALLPAPER_DIR:-$HOME/Pictures/wallpapers}"
INTERVAL="${WALLPAPER_INTERVAL:-300}"

# --- select a backend ---
if command -v awww >/dev/null 2>&1; then
    backend="awww"
elif command -v swww >/dev/null 2>&1; then
    backend="swww"
elif command -v hyprpaper >/dev/null 2>&1; then
    backend="hyprpaper"
else
    echo "No wallpaper backend found (need awww, swww, or hyprpaper)." >&2
    exit 1
fi

# --- load images ---
mapfile -t images < <(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" -o -iname "*.gif" \))

if [ ${#images[@]} -eq 0 ]; then
    echo "No images found in $WALL_DIR" >&2
    exit 1
fi

prev=""

while true; do
    if [ ${#images[@]} -eq 1 ]; then
        selected="${images[0]}"
    else
        while true; do
            selected="${images[RANDOM % ${#images[@]}]}"
            [[ "$selected" != "$prev" ]] && break
        done
    fi

    echo "setting wallpaper ($backend): $selected"
    case "$backend" in
        awww)   awww img "$selected" --transition-type random ;;
        swww)   swww img "$selected" --transition-type fade ;;
        hyprpaper)
            hyprctl hyprpaper preload "$selected"
            hyprctl hyprpaper wallpaper ",$selected"
            ;;
    esac

    prev="$selected"
    sleep "$INTERVAL"
done