#!/usr/bin/env bash
# VPN state (tun/wg/mullvad) + public IP
ip=""; n=0
while true; do
  if [ $((n % 20)) -eq 0 ]; then ip=$(curl -4 -fsS -m 5 https://ifconfig.me 2>/dev/null || echo "offline"); fi
  n=$((n+1))
  if ip -br link | grep -qE '^(tun|wg|proton|mullvad)[^ ]* +(UP|UNKNOWN)'; then v="󰌾"; else v="󰌿"; fi
  echo "$v $ip"
  sleep 15
done
