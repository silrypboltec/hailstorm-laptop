#!/usr/bin/env sh

choice=$(printf "no\nyes" | wofi --dmenu \
  --prompt "Exit MangoWC?" \
  --width 300 \
  --height 150)

if [ "$choice" = "yes" ]; then
    kill $(pidof mango)
else
    return
fi
