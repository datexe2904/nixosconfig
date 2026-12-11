#!/usr/bin/env bash
# Clipboard history indicator for Waybar.
count=$(cliphist list 2>/dev/null | wc -l)
if [ "$count" -gt 0 ]; then
  printf '󰅍 %s\n' "$count"
else
  printf '󰅍\n'
fi
