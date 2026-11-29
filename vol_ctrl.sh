#!/usr/bin/env bash
# vol_ctrl.sh mute | +N% | -N%
# Applies to every sink (laptop, USB, HDMI) so the keys work whatever is playing.
# Volume is capped at 100%: above that PulseAudio/PipeWire amplifies and distorts.

for sink in $(pactl list short sinks | cut -f1); do
    if [[ $1 == mute ]]; then
        pactl set-sink-mute "$sink" toggle
    else
        pactl set-sink-volume "$sink" "$1"
        if [[ $(pactl get-sink-volume "$sink") =~ ([0-9]+)% ]] && (( BASH_REMATCH[1] > 100 )); then
            pactl set-sink-volume "$sink" 100%
        fi
    fi
done
