#!/usr/bin/env bash

SOCKET="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

print_tabs() {
    active_ws=$(hyprctl activeworkspace -j | jq '.id')
    active_addr=$(hyprctl activewindow -j | jq -r '.address')

    hyprctl clients -j | jq -r --argjson ws "$active_ws" --arg active "$active_addr" '
        map(select(.workspace.id == $ws)) |
        map(
            if .address == $active then
                "<span foreground=\"#89b4fa\" weight=\"bold\">" + .title + "</span>"
            else
                .title
            end
        ) |
        join("  ")
    '
}

print_tabs

socat -U - UNIX-CONNECT:$SOCKET | while read -r event; do
    case "$event" in
        *openwindow*|*closewindow*|*movewindow*|*workspace*|*activewindow*)
            print_tabs
            ;;
    esac
done
