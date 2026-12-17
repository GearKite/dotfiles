#!/usr/bin/env bash

# Gracefully close all apps
mapfile -t ids < <(swaymsg -t get_tree -r | jq -r '.. | objects | select(.pid? != null and .pid != 0) | .id')
for id in "${ids[@]}"; do
  swaymsg "[con_id=$id] kill" >/dev/null 2>&1 || true
done

# Clear clipboard history (for security)
cliphist wipe

sleep 1

# Exit Sway
swaymsg exit

sleep 1

# Kill it as well just in case (sometimes it doesn't exit?)
pkill -9 -x sway || true
