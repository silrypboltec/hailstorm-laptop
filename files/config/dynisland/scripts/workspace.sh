#!/usr/bin/env bash
# NaitreHUD/MangoWC tags via mmsg: focused tag in [brackets], others shown if they hold windows
render() {
  mmsg -g -t 2>/dev/null | awk '$2=="tag" { if ($4 % 2 == 1) s = s " [" $3 "]"; else if ($5 > 0) s = s " " $3 } END { print substr(s, 2) }'
}
render
mmsg -w -t 2>/dev/null | while read -r _; do render; done
