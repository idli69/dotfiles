#!/usr/bin/env bash
# install packages, link dotfiles, set gtk prefs and install the sddm theme
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo"

if [[ $EUID -eq 0 ]]; then
    printf 'run as your user, not root\n' >&2
    exit 1
fi
if ! command -v sudo >/dev/null 2>&1; then
    printf 'sudo is required\n' >&2
    exit 1
fi

official=()
aur=()
in_aur=0
while IFS= read -r line; do
    if [[ "$line" == '# aur'* ]]; then
        in_aur=1
        continue
    fi
    line="${line%%#*}"
    line="${line//[[:space:]]/}"
    [[ -n "$line" ]] || continue
    if [[ $in_aur -eq 1 ]]; then
        aur+=("$line")
    else
        official+=("$line")
    fi
done < packages.txt

sudo pacman -S --needed --noconfirm "${official[@]}"

if ((${#aur[@]})); then
    if ! command -v yay >/dev/null 2>&1; then
        printf 'installing yay-bin...\n'
        sudo pacman -S --needed --noconfirm git base-devel
        tmp="$(mktemp -d)"
        trap 'rm -rf "$tmp"' EXIT
        git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
        trap - EXIT
    fi
    yay -S --needed --noconfirm "${aur[@]}"
fi

user="$(id -un)"
relogin=0
if ! id -nG "$user" | tr ' ' '\n' | grep -qx video; then
    sudo usermod -aG video "$user"
    relogin=1
fi

backup_dir="$HOME/.config-backup/$(date +%Y%m%d-%H%M%S)"
backup_used=""
backup_conflicts() {
    local pkg src rel dst

    for pkg in config scripts; do
        while IFS= read -r -d '' src; do
            rel="${src#"$repo/$pkg/"}"
            dst="$HOME/$rel"
            if [[ -e "$dst" || -L "$dst" ]]; then
                if [[ "$(readlink -f "$dst" 2>/dev/null || true)" == "$(readlink -f "$src")" ]]; then
                    continue
                fi
                mkdir -p "$backup_dir/$(dirname "$rel")"
                mv -- "$dst" "$backup_dir/$rel"
                printf 'backed up ~/%s\n' "$rel"
                backup_used="$backup_dir"
            fi
        done < <(find "$repo/$pkg" \( -type f -o -type l \) -print0)
    done
}

backup_conflicts
stow -R --no-folding -d "$repo" -t "$HOME" config scripts

gtk4_dir="$HOME/.config/gtk-4.0"
gtk4_theme="/usr/share/themes/Vague-Green-Dark-MB/gtk-4.0"
mkdir -p "$gtk4_dir"
for item in gtk.css gtk-dark.css assets; do
    src="$gtk4_theme/$item"
    dst="$gtk4_dir/$item"
    if [[ ! -e "$src" ]]; then
        printf 'missing %s, skipping\n' "$src" >&2
        continue
    fi
    if [[ -e "$dst" || -L "$dst" ]]; then
        if [[ "$(readlink -f "$dst" 2>/dev/null || true)" == "$(readlink -f "$src")" ]]; then
            continue
        fi
        mkdir -p "$backup_dir/.config/gtk-4.0"
        mv -- "$dst" "$backup_dir/.config/gtk-4.0/$item"
        printf 'backed up ~/.config/gtk-4.0/%s\n' "$item"
        backup_used="$backup_dir"
    fi
    ln -s "$src" "$dst"
done

hyprpad_dir="${XDG_DATA_HOME:-$HOME/.local/share}/hyprpad"
hyprpad_url="https://github.com/harbefas/hyprpad.git"
hyprpad_commit="2e355d8cc532574c3fd28479e59958767a6e9365"
if [[ ! -d "$hyprpad_dir/.git" ]]; then
    mkdir -p "$(dirname "$hyprpad_dir")"
    git init -q "$hyprpad_dir"
    git -C "$hyprpad_dir" remote add origin "$hyprpad_url"
fi
if ! git -C "$hyprpad_dir" cat-file -e "$hyprpad_commit^{commit}" 2>/dev/null; then
    git -C "$hyprpad_dir" fetch --depth 1 origin "$hyprpad_commit" 2>/dev/null ||
        git -C "$hyprpad_dir" fetch origin
fi
git -C "$hyprpad_dir" checkout -q --detach --force "$hyprpad_commit"
git -C "$hyprpad_dir" apply "$repo/patches/hyprpad-shortcuts.patch"
printf 'hyprpad ready at %s\n' "$hyprpad_dir"

bashrc="$HOME/.bashrc"
if ! grep -qF '.local/bin' "$bashrc" 2>/dev/null; then
    printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$bashrc"
fi

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme Vague-Green-Dark-MB 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme macOS 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-size 28 2>/dev/null || true
    gsettings set org.gnome.desktop.interface font-name 'Adwaita Sans 18' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
fi

sudo install -d /usr/share/sddm/themes/dunes /etc/sddm.conf.d
sudo install -m 644 sddm/dunes/Main.qml /usr/share/sddm/themes/dunes/Main.qml
sudo install -m 644 sddm/dunes/metadata.desktop /usr/share/sddm/themes/dunes/metadata.desktop
sudo install -m 644 sddm/dunes/theme.conf /usr/share/sddm/themes/dunes/theme.conf
sudo install -m 644 config/.config/hypr/wallpaper.png /usr/share/sddm/themes/dunes/wallpaper.png
printf '[Theme]\nCurrent=dunes\n' | sudo tee /etc/sddm.conf.d/10-theme.conf >/dev/null

for unit in NetworkManager.service bluetooth.service; do
    if systemctl cat "$unit" >/dev/null 2>&1; then
        sudo systemctl enable --now "$unit"
    fi
done

printf '\ndone.\n'
if [[ $relogin -eq 1 ]]; then
    printf 'log out and back in for the video group.\n'
fi
if [[ -n "$backup_used" ]]; then
    printf 'old files saved in %s\n' "$backup_used"
fi
printf 'log in through sddm (tty fallback: start-hyprland).\n'
if systemctl is-enabled --quiet sddm.service 2>/dev/null || systemctl is-active --quiet sddm.service 2>/dev/null; then
    printf 'restart sddm to apply the theme: sudo systemctl restart sddm.service\n'
else
    printf 'enable sddm: sudo systemctl enable --now sddm.service\n'
fi
