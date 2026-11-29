#!/usr/bin/env bash

set -u

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------

ROFI_DIR="$HOME/.config/rofi/powermenu/type-1"
ROFI_THEME="style-1"

YES=" Yes"
NO=" No"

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

    rofi \
        -theme-str 'window {
            location: center;
            anchor: center;
            fullscreen: false;
            width: 250px;
        }' \
        -theme-str 'mainbox {
            children: [ "message", "listview" ];
        }' \
        -theme-str 'listview {
            columns: 2;
            lines: 1;
        }' \
        -theme-str 'element-text {
            horizontal-align: 0.5;
        }' \
        -theme-str 'textbox {
            horizontal-align: 0.5;
        }' \
        -dmenu \
        -p "$title" \
        -mesg "$message" \
        -theme "${ROFI_DIR}/${ROFI_THEME}.rasi"
}

# -----------------------------------------------------------------------------
# Ask for confirmation
# -----------------------------------------------------------------------------

confirm() {
    local message="${1:-$DEFAULT_MESSAGE}"
    local title="${2:-Confirmation}"
    local selected

    highlight_window

    selected="$(printf '%s\n%s\n' "$YES" "$NO" |
        confirm_cmd "$message" "$title")"

    [[ "$selected" == "$YES" ]]
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------

confirm "$@"
