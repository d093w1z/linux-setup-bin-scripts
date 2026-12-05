#!/usr/bin/env bash

(
  flock 200

  killall -q polybar
  # A hung polybar can ignore SIGTERM; never wait forever while holding the lock
  for _ in $(seq 20); do pgrep -u $UID -x polybar >/dev/null || break; sleep 0.1; done
  killall -q -9 polybar
  # Module scripts outlive a killed polybar and keep the bspwm socket open unread;
  # once its buffer fills, bspwm blocks and the whole WM freezes. Reap them.
  pkill -u $UID -f 'bspc subscribe desktop_focus'
  pkill -u $UID -f 'audio-switch watch'
  pkill -u $UID -f 'polybar-now-playing'
  pkill -u $UID -fx 'pactl subscribe'

  # Only active monitors (connected-but-off outputs would make polybar fail)
  monitors=$(polybar --list-monitors)
  outputs=$(cut -d: -f1 <<<"$monitors")
  # Tray goes on the internal panel; fall back to the primary output if it's off
  tray_output=eDP-1
  grep -qx "$tray_output" <<<"$outputs" || tray_output=$(awk -F: '/\(primary\)/ {print $1}' <<<"$monitors")

  for m in $outputs; do
    export MONITOR=$m

    if [[ $m == "$tray_output" ]]; then
      polybar --reload mybar_with_tray 200>&- </dev/null >~/bin/logs/polybar-$m.log 2>&1 &
    else
      polybar --reload mybar_no_tray 200>&- </dev/null >~/bin/logs/polybar-$m.log 2>&1 &
    fi
  done
) 200>/var/tmp/polybar-launch.lock

