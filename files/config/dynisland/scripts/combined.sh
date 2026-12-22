#!/usr/bin/env bash
# One island line: a page that rotates every 4s (stats / claude / weather / net).
# Reuses the single-purpose scripts in this folder as background producers.
dir=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d)
pids=()
for n in stats claude weather net record; do
  setsid bash -c 'exec "$0" | while IFS= read -r l; do printf %s "$l" >"$1.t"; mv -f "$1.t" "$1"; done' "$dir/$n.sh" "$tmp/$n" &
  pids+=($!)
done
trap 'for p in "${pids[@]}"; do kill -- "-$p" 2>/dev/null; done; rm -rf "$tmp"; exit 0' EXIT TERM INT HUP

get() { cat "$tmp/$1" 2>/dev/null; }
pages=(stats claude weather net)
while true; do
  page=$(get "${pages[$(( SECONDS / 4 % ${#pages[@]} ))]}")
  rec=$(get record); [[ $rec == *REC* ]] || rec=""
  out="$page"
  [ -n "$rec" ] && out+=" · $rec"
  echo "${out:-…}"
  sleep 1
done
