-- keybinds: SUPER for apps/window actions, ALT for vim-like movement.

local super = "SUPER"
local alt = "ALT"

local function bind(keys, action, description, extra)
    local opts = { description = description }
    for k, v in pairs(extra or {}) do
        opts[k] = v
    end
    hl.bind(keys, action, opts)
end

local function exec(keys, cmd, description, extra)
    bind(keys, hl.dsp.exec_cmd(cmd), description, extra)
end

local function bind_direction(prefix, swap_prefix, key, dir)
    bind(prefix .. key, hl.dsp.focus({ direction = dir }), "Focus " .. dir)
    bind(swap_prefix .. key, hl.dsp.window.swap({ direction = dir }), "Swap window " .. dir)
end

-- apps and window actions
exec(super .. " + Return", "kitty", "Terminal")
exec(super .. " + Space", "fuzzel", "Application launcher")
exec(super .. " + Z", "okular", "Open Okular")
exec(super .. " + E", "kitty -e yazi", "Open Yazi in terminal")
exec(super .. " + N", 'mkdir -p "$HOME/Notes" && kitty -e nvim "$HOME/Notes/index.md"', "Open Notes")
exec(super .. " + V", '"$HOME/.local/bin/clipboard.sh"', "Clipboard history")
exec(super .. " + P", '"$HOME/.local/bin/power.sh"', "Power menu")
exec(super .. " + S", '"$HOME/.local/bin/study-mode.sh"', "Toggle study mode")
exec(super .. " + SHIFT + P", '"$HOME/.local/bin/touchpad.sh"', "Toggle phone touchpad")
exec(super .. " + SHIFT + L", "pidof hyprlock >/dev/null || hyprlock", "Lock screen")

bind(super .. " + Q", hl.dsp.window.close(), "Close window")
bind(super .. " + T", hl.dsp.window.float({ action = "toggle" }), "Toggle floating window")
bind(super .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }), "Toggle fullscreen")

-- workspaces 1-10 (0 is workspace 10)
for i = 1, 10 do
    local key = i % 10
    bind(super .. " + " .. key, hl.dsp.focus({ workspace = i }), "Workspace " .. i)
    bind(super .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end

-- vim-style movement with ALT, arrow keys with SUPER
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    bind_direction(alt .. " + ", alt .. " + SHIFT + ", key, dir)
end
for key, dir in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    bind_direction(super .. " + ", super .. " + SHIFT + ", key, dir)
end

-- master layout and focus cycling
bind(super .. " + bracketleft", hl.dsp.layout("mfact -0.05"), "Decrease master ratio", { repeating = true })
bind(super .. " + bracketright", hl.dsp.layout("mfact +0.05"), "Increase master ratio", { repeating = true })
bind(alt .. " + m", hl.dsp.layout("focusmaster auto"), "Focus master window")
bind(alt .. " + SHIFT + m", hl.dsp.layout("swapwithmaster auto"), "Swap with master window")
bind(alt .. " + Tab", hl.dsp.window.cycle_next(), "Next window")
bind(alt .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), "Previous window")

-- move/resize floating windows with mouse
bind(super .. " + mouse:272", hl.dsp.window.drag(), "Move floating window", { mouse = true })
bind(super .. " + mouse:273", hl.dsp.window.resize(), "Resize floating window", { mouse = true })

-- screenshots
exec("Print", '"$HOME/.local/bin/screenshot.sh" region', "Screenshot region")
exec("SHIFT + Print", '"$HOME/.local/bin/screenshot.sh" full', "Screenshot full screen")

-- media and brightness keys
local locked = { locked = true }
local repeat_opts = { locked = true, repeating = true }
exec("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", "Volume up", repeat_opts)
exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", "Volume down", repeat_opts)
exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Toggle mute", repeat_opts)
exec("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "Toggle microphone mute", repeat_opts)
exec("XF86MonBrightnessUp", "brightnessctl -e4 -n2 set 5%+", "Brightness up", repeat_opts)
exec("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-", "Brightness down", repeat_opts)
exec("XF86AudioNext", "playerctl next", "Next track", locked)
exec("XF86AudioPrev", "playerctl previous", "Previous track", locked)
exec("XF86AudioPlay", "playerctl play-pause", "Play/pause", locked)
exec("XF86AudioPause", "playerctl play-pause", "Play/pause", locked)
