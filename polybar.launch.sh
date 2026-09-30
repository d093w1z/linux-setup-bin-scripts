#!/usr/bin/env bash

(
  flock 200

  killall -q polybar
  while pgrep -u $UID -x polybar >/dev/null; do sleep 0.5; done

  outputs=$(xrandr --query | grep " connected" | cut -d" " -f1)
  # Tray goes on the primary output (bspwmrc makes the external one primary)
  tray_output=$(xrandr --query | awk '/ connected primary/ {print $1}')
  tray_output=${tray_output:-eDP-1}

  for m in $outputs; do
    export MONITOR=$m

    if [[ $m == $tray_output ]]; then
      polybar --reload mybar_with_tray </dev/null >~/bin/logs/polybar-$m.log 2>&1 &
    else
      polybar --reload mybar_no_tray </dev/null >~/bin/logs/polybar-$m.log 2>&1 &
    fi
  done
) 200>/var/tmp/polybar-launch.lock

