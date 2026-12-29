#!/usr/bin/env bash
# power menu with fuzzel
choice="$(printf '%s\n' lock sleep logout reboot off | fuzzel --dmenu --prompt 'power ❯ ')" || exit 0

case "$choice" in
    lock) pidof hyprlock >/dev/null || hyprlock ;;
    sleep) systemctl suspend ;;
    logout) hyprctl dispatch 'hl.dsp.exit()' ;;
    reboot) systemctl reboot ;;
    off) systemctl poweroff ;;
esac
