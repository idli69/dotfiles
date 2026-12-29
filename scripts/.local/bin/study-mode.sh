#!/usr/bin/env bash
# toggle distraction-free study mode: no gaps, monocle, hidden bar, DND.
# saves the previous state so toggling again restores exactly what changed.
set -euo pipefail

state_dir="${XDG_RUNTIME_DIR:-/tmp}/study-mode-$(id -u)"
state_file="$state_dir/state"
mkdir -p "$state_dir"
exec 9>"$state_dir/lock"
flock -w 2 9 || exit 0

die() {
    printf 'study-mode: %s\n' "$*" >&2
    exit 1
}

read_hypr_state() {
    hyprctl repl '
        local g = hl.get_config("general:gaps_in")
        local o = hl.get_config("general:gaps_out")
        local l = hl.get_config("general:layout")
        return g.top .. " " .. g.right .. " " .. g.bottom .. " " .. g.left .. "|" ..
               o.top .. " " .. o.right .. " " .. o.bottom .. " " .. o.left .. "|" .. l
    ' 2>/dev/null
}

enter_study_mode() {
    local snapshot gaps_in gaps_out layout state_re
    snapshot="$(read_hypr_state)" || die "could not read Hyprland state"
    state_re='^[0-9. -]+\|[0-9. -]+\|[A-Za-z0-9_-]+$'
    [[ "$snapshot" =~ $state_re ]] || die "unexpected Hyprland state: $snapshot"
    IFS='|' read -r gaps_in gaps_out layout <<<"$snapshot"

    local tmp="$state_file.tmp.$$"
    printf 'gaps_in="%s"\ngaps_out="%s"\nlayout="%s"\nwaybar=0\ndnd=0\n' \
        "$gaps_in" "$gaps_out" "$layout" >"$tmp"
    mv -f "$tmp" "$state_file"

    local result
    result="$(hyprctl eval 'hl.config({ general = { gaps_in = 0, gaps_out = 0, layout = "monocle" } })' 2>&1 || true)"
    if [[ "$result" != "ok" ]]; then
        rm -f "$state_file"
        die "failed to enable study mode: $result"
    fi

    if pgrep -x waybar >/dev/null 2>&1 && pkill -USR1 -x waybar >/dev/null 2>&1; then
        sed -i 's/^waybar=0$/waybar=1/' "$state_file"
    fi

    if command -v makoctl >/dev/null 2>&1; then
        if ! makoctl mode 2>/dev/null | grep -qx do-not-disturb; then
            if makoctl mode -a do-not-disturb >/dev/null 2>&1; then
                sed -i 's/^dnd=0$/dnd=1/' "$state_file"
            fi
        fi
    fi
}

exit_study_mode() {
    local gaps_in gaps_out layout waybar dnd
    # state file is written only by this script in the line format below.
    source "$state_file"

    [[ -n "${gaps_in:-}" && -n "${gaps_out:-}" && -n "${layout:-}" ]] ||
        die "saved study-mode state is incomplete"
    [[ "$layout" =~ ^[A-Za-z0-9_-]+$ ]] || die "saved layout is invalid"

    local -a gi go
    read -r -a gi <<<"$gaps_in"
    read -r -a go <<<"$gaps_out"
    [[ ${#gi[@]} -eq 4 && ${#go[@]} -eq 4 ]] || die "saved gaps are invalid"

    local n
    for n in "${gi[@]}" "${go[@]}"; do
        [[ "$n" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || die "saved gap value is invalid: $n"
    done

    local eval_str
    eval_str="hl.config({ general = { gaps_in = { top = ${gi[0]}, right = ${gi[1]}, bottom = ${gi[2]}, left = ${gi[3]} }, gaps_out = { top = ${go[0]}, right = ${go[1]}, bottom = ${go[2]}, left = ${go[3]} }, layout = \"${layout}\" } })"

    local result
    result="$(hyprctl eval "$eval_str" 2>&1 || true)"
    [[ "$result" == "ok" ]] || die "failed to restore Hyprland state: $result"

    if [[ "${waybar:-0}" == "1" ]] && pgrep -x waybar >/dev/null 2>&1; then
        pkill -USR1 -x waybar >/dev/null 2>&1 || true
    fi
    if [[ "${dnd:-0}" == "1" ]] && command -v makoctl >/dev/null 2>&1; then
        makoctl mode -r do-not-disturb >/dev/null 2>&1 || true
    fi

    rm -f "$state_file"
}

if [[ -f "$state_file" ]]; then
    exit_study_mode
else
    enter_study_mode
fi
