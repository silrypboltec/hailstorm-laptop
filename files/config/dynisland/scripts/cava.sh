#!/usr/bin/env bash
# Feeds dynisland's visualizer: 6 comma-separated values (0-255) per line.
cfg=$(mktemp)
trap 'rm -f "$cfg"; pkill -P $$ 2>/dev/null' EXIT TERM INT HUP
cat >"$cfg" <<CFG
[general]
bars = 6
framerate = 30
sensitivity = 100
[input]
method = pipewire
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 255
bar_delimiter = 44
frame_delimiter = 10
CFG
unset LD_LIBRARY_PATH   # a stray one can break cava (glibc mismatch)
cava -p "$cfg" | sed -u "s/,\$//"
