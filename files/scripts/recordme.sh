#!/usr/bin/env cached-nix-shell
#!nix-shell -i bash -p yad procps
#!nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/nixos-unstable.tar.gz

randomString=$(echo "$(head /dev/urandom | tr -dc A-Za-z0-9 | head -c 64)")
refreshRate=$(wlr-randr --json | grep refresh | sed 's/\..*,//g;s/.*"refresh"..//g;s/ //g')

if [[ "$refreshRate" != "60" ]]; then
    hz=${refreshRate}
else
    hz="60"
fi

wf-recorder -f $HOME/Videos/Recordings/${randomString}.mp4 --framerate ${hz} &
recorder_pid=$!

yad --indicator --menu=" Recording..." &
yad_pid=$!

wait "$yad_pid"

pkill wf-recorder

fileHash=$(sha256sum $HOME/Videos/Recordings/${randomString}.mp4 | tr ' ' '\n' | awk 'NR==1')

mv $HOME/Videos/Recordings/${randomString}.mp4 $HOME/Videos/Recordings/${fileHash}.mp4

notify-send "Screen Recording" "Saved at '~/Videos/Recording/${fileHash}.mp4'"
