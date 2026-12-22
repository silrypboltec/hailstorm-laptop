#!/usr/bin/env bash
# Claude Code 5h / 7d usage via the DMS plugin's script
while true; do
  eval "$(~/.config/dms/plugins/claudeCodeUsage/get-claude-usage 2>/dev/null | grep -E '^(FIVE_HOUR_UTIL|SEVEN_DAY_UTIL|AUTH_STATE)=')"
  if [ "${AUTH_STATE:-}" = ok ]; then
    export LC_ALL=C; printf '󰚩 5h %.0f%% · 7d %.0f%%\n' "$FIVE_HOUR_UTIL" "$SEVEN_DAY_UTIL"
  else
    echo "󰚩 n/a"
  fi
  sleep 120
done
