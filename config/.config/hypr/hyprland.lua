-- hyprland 0.57 lua config for asus e210ma (1366x768, 4gb ram)

hl.env("XCURSOR_THEME", "macOS")
hl.env("HYPRCURSOR_THEME", "macOS")
hl.env("XCURSOR_SIZE", "28")
hl.env("HYPRCURSOR_SIZE", "28")
hl.env("GTK_THEME", "Vague-Green-Dark-MB")
hl.env("EDITOR", "nvim")
hl.env("VISUAL", "nvim")

hl.monitor({
    output = "eDP-1",
    mode = "1366x768@60",
    position = "0x0",
    scale = 1,
})

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 1,
        col = {
            active_border = "rgba(9c9d8bff)",
            inactive_border = "rgba(3a3836ff)",
        },
        layout = "master",
    },
    decoration = {
        rounding = 6,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = {
        enabled = true,
    },
    input = {
        kb_layout = "us",
        kb_options = "caps:swapescape",
        follow_mouse = 0,
        touchpad = {
            natural_scroll = false,
            tap_to_click = true,
            disable_while_typing = true,
        },
    },
    master = {
        mfact = 0.58,
        new_status = "slave",
    },
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})

-- curves: gentle spring for movement, quick ease-out for fades/popin
hl.curve("gentle", { type = "spring", mass = 1, stiffness = 210, damping = 27 })
hl.curve("quick", { type = "bezier", points = { {0.18, 0.89}, {0.32, 1} } })

hl.animation({ leaf = "global", enabled = true, speed = 1.6, bezier = "quick" })
hl.animation({ leaf = "windows", enabled = true, speed = 2.4, spring = "gentle" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.6, bezier = "quick", style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.2, bezier = "quick", style = "popin 92%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.4, bezier = "quick" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.2, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 1.4, bezier = "quick", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.4, bezier = "quick", style = "fade" })

require("binds")
require("rules")
require("autostart")
