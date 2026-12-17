#!/usr/bin/env bash

set -u

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

ROFI_THEME="$HOME/.config/rofi/tiles.rasi"

# Border used to identify the window awaiting confirmation.
CONFIRM_BORDER_COLOR="#A54242"   # palette alert red

# Default confirmation text.
DEFAULT_MESSAGE="Are you sure?"

# -----------------------------------------------------------------------------
# BSPWM window highlighting
# -----------------------------------------------------------------------------

FOCUSED_NODE=""
ORIGINAL_BORDER_COLOR=""

highlight_window() {
    # Get the currently focused BSPWM node.
    FOCUSED_NODE="$(bspc query -N -n focused 2>/dev/null || true)"

    [[ -z "$FOCUSED_NODE" ]] && return 0

    # Save the user's current BSPWM focused border color.
    ORIGINAL_BORDER_COLOR="$(bspc config focused_border_color 2>/dev/null || true)"

    # Highlight the window currently being acted upon.
    bspc config focused_border_color "$CONFIRM_BORDER_COLOR"
}

restore_window() {
    [[ -z "$ORIGINAL_BORDER_COLOR" ]] && return 0

    bspc config focused_border_color "$ORIGINAL_BORDER_COLOR"
}

# Always restore the original BSPWM appearance.
cleanup() {
    restore_window
}

trap cleanup EXIT INT TERM

# -----------------------------------------------------------------------------
# Confirmation dialog
# -----------------------------------------------------------------------------

confirm_cmd() {
    local message="${1:-$DEFAULT_MESSAGE}"
    local title="${2:-Confirmation}"

    printf "<span size='150%%'>%b</span>\n%s|" '\U000F012C' Yes '\U000F0156' No |
        rofi -dmenu -no-custom -markup-rows -sep '|' -eh 3 -format i \
            -theme "$ROFI_THEME" \
            -theme-str 'window {width: 18em;} listview {columns: 2; lines: 1;} element {padding: 8px 4px;}' \
            -p "$title" \
            -mesg "$message"
}

# -----------------------------------------------------------------------------
# Ask for confirmation
# -----------------------------------------------------------------------------

confirm() {
    local message="${1:-$DEFAULT_MESSAGE}"
    local title="${2:-Confirmation}"
    local selected

    highlight_window

    selected="$(confirm_cmd "$message" "$title")"

    [[ "$selected" == 0 ]]
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------

confirm "$@"
