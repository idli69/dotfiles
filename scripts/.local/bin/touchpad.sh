#!/usr/bin/env bash
# toggle hyprpad and its QR code window on the current workspace
set -euo pipefail

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/hyprpad"
server="$HOME/.local/share/hyprpad/hyprpad.py"
port=8123
token_file="$state_dir/token"
server_pid_file="$state_dir/server.pid"
qr_pid_file="$state_dir/qr.pid"
qr_file="$state_dir/qr.txt"

umask 077
mkdir -p "$state_dir"
chmod 700 "$state_dir"
exec 9>"$state_dir/lock"
flock -w 2 9 || exit 0

matches() {
    local pid="$1" pattern="$2"
    [[ "$pid" =~ ^[0-9]+$ ]] || return 1
    kill -0 "$pid" 2>/dev/null || return 1
    [[ -r "/proc/$pid/cmdline" ]] || return 1
    tr '\0' ' ' <"/proc/$pid/cmdline" | grep -qF -- "$pattern"
}

alive() {
    local pid
    pid="$(cat "$1" 2>/dev/null || true)"
    matches "$pid" "hyprpad.py"
}

stop_pid() {
    local file="$1" pattern="$2" pid
    pid="$(cat "$file" 2>/dev/null || true)"
    if matches "$pid" "$pattern"; then
        kill "$pid" 2>/dev/null || true
    fi
}

stop() {
    stop_pid "$qr_pid_file" "hyprpad-qr"
    stop_pid "$server_pid_file" "hyprpad.py"
    rm -f "$qr_pid_file" "$server_pid_file" "$qr_file"
}

if alive "$server_pid_file"; then
    stop
    exit 0
fi

rm -f "$server_pid_file" "$qr_pid_file" "$qr_file"
if [[ ! -f "$server" ]]; then
    printf 'touchpad: missing %s (run install.sh)\n' "$server" >&2
    exit 1
fi

if [[ ! -s "$token_file" ]]; then
    python3 -c 'import secrets; print(secrets.token_urlsafe(24))' >"$token_file.tmp"
    chmod 600 "$token_file.tmp"
    mv -f "$token_file.tmp" "$token_file"
fi
chmod 600 "$token_file"
token="$(<"$token_file")"

ip_addr="$(ip -4 -o addr show dev wlan0 2>/dev/null |
    awk '{split($4, a, "/"); print a[1]; exit}')"
if [[ -z "$ip_addr" ]]; then
    printf 'touchpad: no wlan0 IPv4 address\n' >&2
    exit 1
fi
url="http://$ip_addr:$port/?t=$token"

nohup env HYPRPAD_TOKEN="$token" HYPRPAD_PORT="$port" \
    python3 "$server" >/dev/null 2>&1 9>&- &
server_pid=$!
printf '%s\n' "$server_pid" >"$server_pid_file"

ready=0
for _ in $(seq 1 20); do
    if ! kill -0 "$server_pid" 2>/dev/null; then
        break
    fi
    if curl -fsS --max-time 1 \
        "http://127.0.0.1:$port/api/status?t=$token" >/dev/null 2>&1; then
        ready=1
        break
    fi
    sleep 0.1
done
if [[ "$ready" != 1 ]]; then
    stop
    printf 'touchpad: server did not start on port %s\n' "$port" >&2
    exit 1
fi

{
    printf 'Phone touchpad\n'
    printf 'scan on the same wifi\n\n'
    printf '%s' "$url" | qrencode -t ANSIUTF8
    printf '\nSUPER+SHIFT+P to stop\n'
} >"$qr_file"
chmod 600 "$qr_file"

nohup kitty --class hyprpad-qr --title "Phone touchpad" -o font_size=10 \
    sh -c 'cat "$1"; sleep infinity' sh "$qr_file" >/dev/null 2>&1 9>&- &
printf '%s\n' "$!" >"$qr_pid_file"
