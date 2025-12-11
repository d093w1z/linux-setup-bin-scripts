#!/usr/bin/env bash

# Get all MPRIS players
players=$(playerctl --list-all)

# Find the first player that is currently playing
playing_player=""
while read -r p; do
    status=$(playerctl -p "$p" status 2>/dev/null)
    if [[ "$status" == "Playing" ]]; then
        playing_player="$p"
        break
    fi
done <<< "$players"

# Exit if none found
[[ -z "$playing_player" ]] && exit 0

# Get player application class (e.g., spotify, firefox, vlc)
class=$(playerctl -p "$playing_player" metadata --format '{{playerName}}')

# Find bspwm node whose WM_CLASS matches the player
node=$(bspc query -N -n .window | while read -r wid; do
    wclass=$(xprop -id "$wid" WM_CLASS 2>/dev/null | awk -F\" '{print $4}')
    if [[ "${wclass,,}" == "${class,,}" ]]; then
        echo "$wid"
        break
    fi
done)

# Focus the window if found
[[ -n "$node" ]] && bspc node "$node" -f

