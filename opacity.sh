#!/usr/bin/env bash
set -euo pipefail

# Save this Hyprland session's values so another Omarchy theme gets them back.
command -v hyprctl >/dev/null || exit 0
command -v jq >/dev/null || exit 0
session="${HYPRLAND_INSTANCE_SIGNATURE:-default}"
state_dir="${XDG_RUNTIME_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}}/folio-opacity"
state="$state_dir/$session"

option() {
    hyprctl -j getoption "decoration:$1" | jq -er '.float | select(type == "number")'
}

case "${1:-}" in
    on)
        if [[ ! -f "$state" ]]; then
            active=$(option active_opacity)
            inactive=$(option inactive_opacity)
            mkdir -p -- "$state_dir"
            printf '%s %s\n' "$active" "$inactive" > "$state"
        fi
        hyprctl keyword decoration:active_opacity 1.0 >/dev/null
        hyprctl keyword decoration:inactive_opacity 0.72 >/dev/null
        ;;
    off)
        if [[ -f "$state" ]]; then
            read -r active inactive < "$state"
            hyprctl keyword decoration:active_opacity "$active" >/dev/null
            hyprctl keyword decoration:inactive_opacity "$inactive" >/dev/null
            rm -- "$state"
        fi
        ;;
    *)
        echo "Uso: opacity.sh on|off" >&2
        exit 2
        ;;
esac
