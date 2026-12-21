#!/usr/bin/env bash

kittyConfig="$HOME/.config/kitty/dank-theme.conf"

if [[ ! -f "$kittyConfig" ]]; then
    notify-send "Error" "Could not find DMS Generated Kitty Theme!"
    exit 1
fi

foreground=$(echo "$(cat $kittyConfig | grep -E "^foreground" | awk '{print $2}')")
background=$(echo "$(cat $kittyConfig | grep -E "^background" | awk '{print $2}')")
selection_foreground=$(echo "$(cat $kittyConfig | grep -E "^selection_foreground" | awk '{print $2}')")
selection_background=$(echo "$(cat $kittyConfig | grep -E "^selection_background" | awk '{print $2}')")

dmenu-wl_run \
    --insensitive \
    --prompt "Run:" \
    --font-name "DejaVu Sans Mono Bold 16" \
    --height 24 \
    --normal-foreground "${foreground}" \
    --normal-background "${background}99" \
    --selected-foreground "${selection_foreground}" \
    --selected-background "${selection_background}"
