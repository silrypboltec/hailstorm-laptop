#!/usr/bin/env bash

layout=$(echo -e \
     "Scroller\nVertical Scroller\nInfinite" \
    | durios dmenu \
             --placeholder "" \
             --no-section \
             --no-quick-look \
             --no-footer \
             --no-metadata \
             --navigation-title "Choose a Layout")

if [[ "$layout" == "Scroller" ]]; then
    hud-msg -l "S"
elif [[ "$layout" == "Vertical Scroller" ]]; then
    hud-msg -l "VS"
elif [[ "$layout" == "Infinite" ]]; then
    hud-msg -l "INF"
else
    exit 1
fi
