#!/usr/bin/env bash
# wttr.in Berlin (matches your gammastep coords); change the city as needed. Nerd Font weather glyphs.
icon() {
  case "${1,,}" in
    *thunder*) echo 󰖓;; *snow*|*sleet*|*ice*|*blizzard*) echo 󰖘;; *rain*|*drizzle*|*shower*) echo 󰖗;;
    *fog*|*mist*|*haze*) echo 󰖑;; *partly*) echo 󰖕;; *cloud*|*overcast*) echo 󰖐;; *sun*|*clear*) echo 󰖙;; *) echo 󰖐;;
  esac
}
while true; do
  if w=$(curl -fsS -m 10 'https://wttr.in/Berlin?format=%C|%t' 2>/dev/null) && [[ $w == *"|"* ]]; then
    echo "$(icon "${w%%|*}") ${w##*|}"
  else
    echo "󰖐 n/a"
  fi
  sleep 900
done
