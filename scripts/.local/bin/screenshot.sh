#!/usr/bin/env bash
# region: slurp -> grim -> swappy (ctrl+c copies, ctrl+s saves, esc quits).
# full: capture whole screen, save to ~/Pictures/Screenshots and copy.
set -euo pipefail

mode="${1:-region}"
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"

notify() {
    command -v notify-send >/dev/null 2>&1 &&
        notify-send -a Screenshot "Screenshot" "$1" 2>/dev/null || true
}

case "$mode" in
    region)
        geometry="$(slurp -b '#141415cc' -c '#9c9d8bff' -s '#9c9d8b55' -w 1 -f '%x,%y %wx%h')" || exit 0
        tmp="$(mktemp "${TMPDIR:-/tmp}/screenshot-XXXXXX.png")"
        trap 'rm -f "$tmp"' EXIT
        grim -g "$geometry" "$tmp"
        swappy -f "$tmp"
        ;;

    full)
        out="$dir/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
        grim "$out"
        if wl-copy <"$out"; then
            notify "Saved and copied: $out"
        else
            notify "Saved: $out"
        fi
        ;;

    *)
        printf 'usage: %s [region|full]\n' "$0" >&2
        exit 2
        ;;
esac
