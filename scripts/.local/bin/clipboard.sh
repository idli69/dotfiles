#!/usr/bin/env bash
# pick a cliphist entry with fuzzel and restore it to the clipboard.
set -euo pipefail

selection="$(cliphist list | fuzzel --dmenu --prompt 'clip ❯ ')" || exit 0
[[ -n "$selection" ]] || exit 0

printf '%s\n' "$selection" | cliphist decode | wl-copy
