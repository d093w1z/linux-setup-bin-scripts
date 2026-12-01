#!/usr/bin/env bash
# vol_ctrl.sh mute | +N% | -N%
# Acts on the default output only (switch outputs with ~/bin/audio-switch), so the
# keys, polybar's number and its scroll wheel all control the same device.
# -l 1.0 caps volume at 100%: above that PipeWire amplifies and distorts.

sink=@DEFAULT_AUDIO_SINK@
case $1 in
    mute) wpctl set-mute "$sink" toggle ;;
    +*)   wpctl set-mute "$sink" 0; wpctl set-volume -l 1.0 "$sink" "${1#+}+" ;;
    -*)   wpctl set-volume "$sink" "${1#-}-" ;;
    *)    echo "usage: $0 mute|+N%|-N%" >&2; exit 1 ;;
esac
