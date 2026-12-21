#!/usr/bin/env bash

randomString=$(echo "$(head /dev/urandom | tr -dc A-Za-z0-9 | head -c 64)")
refreshRate=$(wlr-randr --json | grep refresh | sed 's/\..*,//g;s/.*"refresh"..//g;s/ //g')

if [[ "$refreshRate" != "60" ]]; then
    hz=${refreshRate}
else
    hz="60"
fi

wf-recorder \
    -f $HOME/Videos/Recordings/${randomString}.mp4 \
    --framerate ${hz}

fileHash=$(sha256sum $HOME/Videos/Recordings/${randomString}.mp4 | tr ' ' '\n' | awk 'NR==1')

mv $HOME/Videos/Recordings/${randomString}.mp4 $HOME/Videos/Recordings/${fileHash}.mp4

notify-send "Screen Recording" "Saved at '~/Videos/Recording/${fileHash}.mp4'"
