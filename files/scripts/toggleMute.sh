#!/usr/bin/env bash

sh -c "pactl set-sink-mute $(pactl list sinks | grep -E 'Name:|Description:' | awk 'NR==1 {print $2}' | tee) toggle"
