-- window and workspace rules

-- keep apps from fighting hyprland's tiling for maximize requests
hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- floating tui helpers, 70% of the screen
hl.window_rule({
    name = "float-tui",
    match = { class = "^(bluetui|wiremix|nmtui)$" },
    float = true,
    center = true,
    size = { "monitor_w * 0.7", "monitor_h * 0.7" },
})

-- file pickers
hl.window_rule({
    name = "float-picker",
    match = { class = "^xdg-desktop-portal-gtk$" },
    float = true,
    center = true,
})

-- thunar progress and confirm dialogs
hl.window_rule({
    name = "float-thunar-dialog",
    match = { class = "^thunar$", title = "^(File Operation Progress|Confirm to replace files|Attention)$" },
    float = true,
    center = true,
})

-- screenshot annotator
hl.window_rule({
    name = "swappy-float",
    match = { class = "^swappy$" },
    float = true,
    center = true,
})

-- phone touchpad QR code
hl.window_rule({
    name = "hyprpad-qr",
    match = { class = "^hyprpad-qr$" },
    float = true,
    center = true,
    size = { "monitor_w * 0.38", "monitor_h * 0.68" },
})

-- purpose workspaces: class names checked with hyprctl clients
local workspaces = {
    [1] = { "neovide", "dev.zed.Zed" },
    [2] = { "chromium", "librewolf" },
    [3] = { "freetube", "chrome-www.youtube.com__-Default", "mpv" },
    [4] = { "org.telegram.desktop", "chrome-web.whatsapp.com__-Default" },
}

-- stay on the current workspace (never caught by workspace 5)
local stay = {
    "kitty", "bluetui", "wiremix", "nmtui",
    "xdg-desktop-portal-gtk", "org.kde.polkit-kde-authentication-agent-1",
    "swappy", "fuzzel", "org.kde.okular", "hyprpad-qr",
}

local function regex(list, empty)
    local escaped = {}
    for _, name in ipairs(list) do
        escaped[#escaped + 1] = (name:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "\\%1"))
    end
    if empty then
        escaped[#escaped + 1] = ""
    end
    return "^(" .. table.concat(escaped, "|") .. ")$"
end

local assigned = {}
for ws, classes in ipairs(workspaces) do
    hl.window_rule({
        name = "workspace-" .. ws,
        match = { class = regex(classes) },
        workspace = tostring(ws),
    })
    for _, name in ipairs(classes) do
        assigned[#assigned + 1] = name
    end
end
for _, name in ipairs(stay) do
    assigned[#assigned + 1] = name
end

-- everything else goes to workspace 5; exclude rules 1-4, stay classes and empty popups
hl.window_rule({
    name = "workspace-5",
    match = {
        class = "negative:" .. regex(assigned, true),
        title = "negative:^(File Operation Progress|Confirm to replace files|Attention)$",
    },
    workspace = "5",
})

-- persistent workspaces 1-5 keep the bar layout stable
for i = 1, 5 do
    hl.workspace_rule({
        workspace = tostring(i),
        persistent = true,
    })
end
