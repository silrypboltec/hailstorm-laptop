#!/usr/bin/env bash

layout=$(echo -e \
     "Scroller\nVertical Scroller\nTile\nTGMix\nGrid\nMonocle\nInfinite" \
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
elif [[ "$layout" == "Tile" ]]; then
    hud-msg -l "T"
elif [[ "$layout" == "TGMix" ]]; then
    hud-msg -l "TG"
elif [[ "$layout" == "Grid" ]]; then
    hud-msg -l "G"
elif [[ "$layout" == "Monocle" ]]; then
    hud-msg -l "M"
elif [[ "$layout" == "Infinite" ]]; then
    hud-msg -l "INF"
else
    exit 1
fi
