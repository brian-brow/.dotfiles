#!/usr/bin/env bash
# Starts a screen recording, or stops and saves the one that is running.
# Drag to record a region, click to record the whole monitor, Esc to cancel.
# Recordings go to ~/Videos/Recordings with desktop audio, no microphone.

set -euo pipefail

unit=screenrecord.service

if systemctl --user is-active --quiet "$unit"; then
  systemctl --user stop "$unit"
  exit
fi

# A second click while choosing an area shouldn't open a second picker.
pidof -q slurp && exit

# slurp waits for predefined areas on stdin, which Quickshell never closes.
area=$(slurp -o -f "%wx%h+%x+%y" < /dev/null) || exit 0

dir="$HOME/Videos/Recordings"
mkdir -p "$dir"

# A systemd unit rather than a child process, so reloading Quickshell doesn't
# end the recording. The recorder saves the file on SIGINT.
systemd-run --user --quiet --collect --unit="$unit" \
  --property=KillSignal=SIGINT --property=KillMode=mixed \
  gpu-screen-recorder -w region -region "$area" -f 60 -a default_output \
  -o "$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
