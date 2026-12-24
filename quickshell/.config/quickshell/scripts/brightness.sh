#!/usr/bin/env bash
# Changes the screen brightness, then shows the OSD.
# Usage: brightness.sh +STEP | -STEP   (STEP is a percentage, e.g. +5)

set -euo pipefail

# Steps follow a curve (raw = max * percent^exponent) so changes feel even to
# the eye; -n2 keeps the screen from going fully dark.
exponent=2

case ${1:-} in
  +[0-9]*) brightnessctl -q -e"$exponent" -n2 set "${1#+}%+" ;;
  -[0-9]*) brightnessctl -q -e"$exponent" -n2 set "${1#-}%-" ;;
  *)
    echo "usage: brightness.sh +STEP | -STEP" >&2
    exit 1
    ;;
esac

# brightnessctl -m prints "device,class,current,percent,max". The percent there
# is linear, so it's mapped back onto the same curve the steps use; otherwise the
# OSD bar would crawl at the top and jump at the bottom.
IFS=, read -r _ _ current _ max < <(brightnessctl -m)
value=$(awk -v c="$current" -v m="$max" -v e="$exponent" 'BEGIN { print int((c / m) ^ (1 / e) * 100 + 0.5) }')

qs ipc call osd display brightness "$value"
