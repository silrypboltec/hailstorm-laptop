#!/usr/bin/env bash

hud-msg get \
        monitors \
    | jq \
          -r '.monitors[].tags[] | "Index: \(.index) | Layout: \(.layout) | Clients: \(.client_count)"' \
    | sed 's/: V/: Vertical /g;s/: C/: Center /g;s/: R/: Right /g' \
    | sed 's/S /Scroller /g;s/: INF /: Infinite /g;s/T /Tiling /g;s/G /Grid /g;s/: M /: Monocle /g;s/: TGrid/: Tiling Grid /g'
