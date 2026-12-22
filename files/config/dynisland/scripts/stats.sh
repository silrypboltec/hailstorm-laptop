#!/usr/bin/env bash
# CPU / RAM / disk, refreshed every 3s
prev_t=0; prev_i=0
while true; do
  read -r _ u n s i w q sq _ < /proc/stat
  t=$((u+n+s+i+w+q+sq)); idle=$((i+w))
  cpu=$(( 100*( (t-prev_t) - (idle-prev_i) ) / ( (t-prev_t) > 0 ? (t-prev_t) : 1 ) ))
  prev_t=$t; prev_i=$idle
  mem=$(free | awk '/Mem:/{printf "%d", $3*100/$2}')
  disk=$(df --output=pcent / | tail -1 | tr -d ' %')
  echo "󰍛 ${cpu}%  󰘚 ${mem}%  󰋊 ${disk}%"
  sleep 3
done
