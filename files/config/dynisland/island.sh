#!/usr/bin/env bash
# island.sh toggle  start the self-restarting dynisland (launch.sh) in the background; if it is already running, stop it
# island.sh reserve  toggle reserved space (windows avoid the island) <-> overlay (island floats over windows)
# island.sh kill    kill everything dynisland-related: launcher loop, daemon, scripts, every cava
dir=$(cd "$(dirname "$0")" && pwd)
RUN="${XDG_RUNTIME_DIR:-/tmp}"
lock="$RUN/dynisland-launch.lock"

running() { ! flock -n "$lock" true 2>/dev/null || pgrep -f '(^|/)\.?dynisland(-wrapped)? daemon$' >/dev/null; }

# print pid and all its descendants
tree() { local p; for p in "$@"; do echo "$p"; tree $(pgrep -P "$p"); done; }

killall_island() {
  # 1) launcher loops first, so nothing gets restarted
  pids=$(pgrep -f 'dynisland/launch\.sh') && kill $(tree $pids) 2>/dev/null
  # 2) daemon + script processes, with their children (sleep, mmsg, curl, ...)
  roots=$(pgrep -f '(^|/)\.?dynisland(-wrapped)? daemon$|dynisland/scripts/')
  [ -n "$roots" ] && all=$(tree $roots) && kill $all 2>/dev/null
  pkill -x cava
  sleep 1
  # 3) anything that ignored SIGTERM
  [ -n "$all" ] && kill -9 $all 2>/dev/null
  pkill -9 -x cava
  pkill -9 -f '(^|/)\.?dynisland(-wrapped)? daemon$'
  rm -f "$RUN/dynisland/dynisland.sock"
}

reserve() {
  local ron="$dir/dynisland.ron" cur h new
  # only the "center" window reserves space (one zone for the whole bar; per-window zones would stack)
  cur=$(sed -n '/"center": (/,/exclusive_zone/{/exclusive_zone/p}' "$ron" | grep -oE -- '-?[0-9]+' | tail -1)
  h=$(grep -m1 -oE 'minimal_height: [0-9]+' "$ron" | grep -oE '[0-9]+$')
  local memo="$dir/.reserve_zone"   # remembers your last reserved size across toggles
  if [ "$cur" = "-1" ]; then new=$(cat "$memo" 2>/dev/null || echo "$h"); echo "reserving space (${new}px)"
  else echo "$cur" >"$memo"; new=-1; echo "overlay mode (no reserved space)"; fi
  sed -i "/\"center\": (/,/exclusive_zone/s/exclusive_zone: -\?[0-9]\+/exclusive_zone: $new/" "$ron"
  # `dynisland reload` freezes the island when the layer-shell zone changes, so restart it instead
  if running; then killall_island; setsid -f "$dir/launch.sh" >/dev/null 2>&1; fi
}

case "$1" in
  reserve) reserve ;;
  toggle)
    if running; then killall_island; echo "dynisland stopped"
    else setsid -f "$dir/launch.sh" >/dev/null 2>&1; echo "dynisland started"; fi ;;
  kill) killall_island; echo "dynisland killed" ;;
  *) echo "usage: ${0##*/} toggle|reserve|kill" >&2; exit 1 ;;
esac
