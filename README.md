# dotfiles

minimal warm arch + hyprland lua setup for asus e210ma (1366x768).

![desktop](screenshot.png)

## install

```bash
./install.sh
```

## workspaces

| ws | apps |
| --- | --- |
| 1 | code (`zed`, `neovide`) |
| 2 | web (`chromium`, `librewolf`) |
| 3 | media (`freetube`, `mpv`, youtube) |
| 4 | chat (`telegram`, whatsapp) |
| 5 | everything else |

`kitty`, floating tools (`bluetui`, `wiremix`, `nmtui`), file pickers, dialogs, polkit, `swappy`, `fuzzel`, and empty-class popups stay on the current workspace.

`SUPER+SHIFT+P` toggles the phone touchpad and shows a QR code on the current workspace; scan it on the same wifi.
It needs `/dev/uinput` access and `8123/tcp` allowed on `wlan0` only; the token is kept in `~/.local/state/hyprpad/token`.

## keys

| keys | action |
| --- | --- |
| `SUPER+Return` | kitty |
| `SUPER+Space` | fuzzel |
| `SUPER+Q` / `T` / `F` | close / float / fullscreen |
| `SUPER+Z` / `E` / `N` | okular / yazi / notes |
| `SUPER+V` | clipboard history |
| `SUPER+P` | power menu |
| `SUPER+SHIFT+P` | phone touchpad + QR |
| `SUPER+S` | study mode |
| `SUPER+SHIFT+L` | lock screen |
| `SUPER+1..0` / `SHIFT+1..0` | switch / move workspace |
| `ALT+h/j/k/l` / `SHIFT` | focus / swap |
| `SUPER+arrows` / `SHIFT` | focus / swap |
| `ALT+m` / `SHIFT+m` | focus / swap master |
| `ALT+Tab` / `SHIFT+Tab` | next / prev window |
| `SUPER+[` / `]` | master ratio |
| `Print` / `SHIFT+Print` | region / full screenshot |

## sddm undo (from a tty)

```bash
sudo rm -f /etc/sddm.conf.d/10-theme.conf
sudo systemctl restart sddm.service
# or disable sddm
sudo systemctl disable --now sddm.service
```
