#!/usr/bin/env bash
# Changes the default output's volume, then shows the OSD.
# Usage: volume.sh +STEP | -STEP | mute   (STEP is a percentage, e.g. +5)

set -euo pipefail

sink=@DEFAULT_AUDIO_SINK@

case ${1:-} in
  mute)
    wpctl set-mute "$sink" toggle
    ;;
  +[0-9]*)
    wpctl set-volume -l 1 "$sink" "${1#+}%+"
    wpctl set-mute "$sink" 0
    ;;
  -[0-9]*)
    wpctl set-volume "$sink" "${1#-}%-"
    wpctl set-mute "$sink" 0
    ;;
  *)
    echo "usage: volume.sh +STEP | -STEP | mute" >&2
    exit 1
    ;;
esac

# wpctl prints "Volume: 0.45", with " [MUTED]" appended when muted.
read -r _ fraction muted < <(wpctl get-volume "$sink")
value=$(awk -v v="$fraction" 'BEGIN { print int(v * 100 + 0.5) }')

kind=volume
[[ ${muted:-} == "[MUTED]" ]] && kind=volume-muted

qs ipc call osd display "$kind" "$value"
