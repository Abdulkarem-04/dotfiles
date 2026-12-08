-- Hyprland 0.57 Modular Lua Configuration
local home = os.getenv("HOME") or "/home/dezba"

local function safe_dofile(path, fallback)
    local ok, res = pcall(dofile, path)
    if ok and type(res) == "table" then
        return res
    end
    return fallback
end

local prefs = safe_dofile(home .. "/.config/hypr/preferences.lua", {
    gaps_in = 4,
    gaps_out = 10,
    border_size = 1,
    rounding = 10,
    blur_enabled = true,
    blur_size = 6,
    blur_passes = 3,
    animations_enabled = true,
    animation_speed = 1.0,
    resize_on_border = true,
    natural_scroll = false,
    tap_to_click = true,
    tap_and_drag = true,
    sensitivity = 0.0,
    cursor_theme = "Bibata-Modern-Ice",
    cursor_size = 20,
    glass_enabled = true,
    glass_opacity_active = 0.92,
    glass_opacity_inactive = 0.88,
    glass_apps = { "org.kde.dolphin" },
    waybar_start_hidden = false,
    osd_only_when_bar_hidden = true,
})

local colors = safe_dofile(home .. "/.config/hypr/colors.lua", {
    active_border = "rgba(e2e2e2d9)",
    inactive_border = "rgba(47474759)",
    shadow_color = 0x66000000,
})

------------------
---- MONITORS ----
------------------
local monitors_custom = home .. "/.config/hypr/monitors.lua"
local mon_f = io.open(monitors_custom, "r")
if mon_f then
    mon_f:close()
    pcall(dofile, monitors_custom)
else
    hl.monitor({
        output   = "eDP-1",
        mode     = "1920x1080@60",
        position = "auto",
        scale    = 1,
    })
    hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = "auto",
    })
end

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher -t"

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
local csize = tostring(prefs.cursor_size or 20)
local ctheme = prefs.cursor_theme or "Bibata-Modern-Ice"

hl.env("XCURSOR_THEME", ctheme)
hl.env("XCURSOR_SIZE", csize)
hl.env("HYPRCURSOR_SIZE", csize)
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function()
    local init_hidden = prefs.waybar_start_hidden and "1" or "0"
    local init_osd_always = (prefs.osd_only_when_bar_hidden == false) and "1" or "0"
    hl.exec_cmd(string.format(
        "mkdir -p ~/.cache && echo %s > ~/.cache/hypr-waybar-hidden && echo %s > ~/.cache/hypr-osd-always",
        init_hidden, init_osd_always
    ))
    hl.exec_cmd("~/.local/bin/hypr-csd-sync")
    hl.exec_cmd(string.format("hyprctl setcursor %s %s", ctheme, csize))
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("~/.local/bin/hypr-theme apply --wallpaper")
    hl.exec_cmd("sh -c '~/.local/bin/hypr-waybar-gen && exec waybar'")
    hl.exec_cmd("swaync")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hyprlauncher -d")
    hl.exec_cmd("~/.local/bin/arch-hub --daemon")
    hl.exec_cmd("~/.local/bin/hypr-spotlight --daemon")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in  = prefs.gaps_in or 4,
        gaps_out = prefs.gaps_out or 10,
        border_size = prefs.border_size or 1,
        col = {
            active_border   = colors.active_border,
            inactive_border = colors.inactive_border,
        },
        resize_on_border = prefs.resize_on_border ~= false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        rounding       = prefs.rounding or 10,
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled      = true,
            range        = 16,
            render_power = 3,
            color        = colors.shadow_color or 0x66000000,
        },
        blur = {
            enabled  = prefs.blur_enabled ~= false,
            size     = prefs.blur_size or 6,
            passes   = prefs.blur_passes or 3,
            vibrancy = 0.16,
        },
    },

    animations = {
        enabled = prefs.animations_enabled ~= false,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = prefs.sensitivity or 0.0,
        touchpad = {
            natural_scroll = prefs.natural_scroll == true,
            tap_to_click   = prefs.tap_to_click ~= false,
            tap_and_drag   = prefs.tap_and_drag ~= false,
        },
    },
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

--------------------
---- ANIMATIONS ----
--------------------
local spd = prefs.animation_speed or 1.0
local function s(val)
    return math.max(0.5, val / spd)
end

hl.curve("fluent",     { type = "bezier", points = { {0.16, 1},   {0.3, 1}    } })
hl.curve("snappy",     { type = "bezier", points = { {0.22, 1},   {0.36, 1}   } })
hl.curve("smoothOut",  { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.02} } })
hl.curve("linear",     { type = "bezier", points = { {0, 0},      {1, 1}      } })
hl.curve("springFast", { type = "spring", mass = 1, stiffness = 320, damping = 28 })

hl.animation({ leaf = "global",             enabled = true, speed = s(6),   bezier = "fluent" })
hl.animation({ leaf = "border",             enabled = true, speed = s(4.5), bezier = "fluent" })
hl.animation({ leaf = "windows",            enabled = true, speed = s(4.2), spring = "springFast" })
hl.animation({ leaf = "windowsIn",          enabled = true, speed = s(3.8), spring = "springFast", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",         enabled = true, speed = s(2.4), bezier = "fluent",     style = "popin 92%" })
hl.animation({ leaf = "windowsMove",        enabled = true, speed = s(3.8), spring = "springFast" })
hl.animation({ leaf = "fade",               enabled = true, speed = s(2.8), bezier = "fluent" })
hl.animation({ leaf = "fadeIn",             enabled = true, speed = s(2.8), bezier = "fluent" })
hl.animation({ leaf = "fadeOut",            enabled = true, speed = s(2.2), bezier = "fluent" })
hl.animation({ leaf = "layers",             enabled = true, speed = s(3.2), bezier = "snappy" })
hl.animation({ leaf = "layersIn",           enabled = true, speed = s(3.0), bezier = "snappy",     style = "popin 94%" })
hl.animation({ leaf = "layersOut",          enabled = true, speed = s(2.0), bezier = "fluent",     style = "fade" })
hl.animation({ leaf = "fadeLayersIn",       enabled = true, speed = s(2.5), bezier = "fluent" })
hl.animation({ leaf = "fadeLayersOut",      enabled = true, speed = s(1.8), bezier = "fluent" })
hl.animation({ leaf = "workspaces",         enabled = true, speed = s(3.6), bezier = "fluent",     style = "slide" })
hl.animation({ leaf = "workspacesIn",       enabled = true, speed = s(3.6), bezier = "fluent",     style = "slide" })
hl.animation({ leaf = "workspacesOut",      enabled = true, speed = s(3.6), bezier = "fluent",     style = "slide" })
hl.animation({ leaf = "specialWorkspaceIn", enabled = true, speed = s(3.4), bezier = "smoothOut",  style = "slidefadevert -15%" })
hl.animation({ leaf = "specialWorkspaceOut",enabled = true, speed = s(2.8), bezier = "fluent",     style = "slidefadevert -15%" })
hl.animation({ leaf = "zoomFactor",         enabled = true, speed = s(5.0), bezier = "snappy" })

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"

-- Apps & Overlays
hl.bind("SUPER + Super_L",               hl.dsp.exec_cmd(home .. "/.local/bin/hypr-spotlight --toggle"),    { release = true, desc = "Apps | Open Spotlight launcher (tap Super)" })
hl.bind(mainMod .. " + Q",             hl.dsp.exec_cmd(terminal),                                          { desc = "Apps | Open Kitty terminal" })
hl.bind(mainMod .. " + R",             hl.dsp.exec_cmd(menu),                                              { desc = "Apps | Toggle classic launcher (Super+R)" })
hl.bind(mainMod .. " + E",             hl.dsp.exec_cmd(fileManager),                                       { desc = "Apps | Open Dolphin file manager" })
hl.bind(mainMod .. " + A",             hl.dsp.exec_cmd(home .. "/.local/bin/arch-hub toggle"),             { desc = "Panels | Toggle Arch Hub" })
hl.bind(mainMod .. " + N",             hl.dsp.exec_cmd("swaync-client -t -sw"),                            { desc = "Panels | Toggle Notifications" })
hl.bind(mainMod .. " + B",             hl.dsp.exec_cmd(home .. "/.local/bin/hypr-bar-toggle"),             { desc = "Panels | Show or hide top bar" })
hl.bind(mainMod .. " + I",             hl.dsp.exec_cmd(home .. "/.local/bin/hypr-settings"),               { desc = "Panels | Open Hyprland Settings" })
hl.bind(mainMod .. " + W",             hl.dsp.exec_cmd(home .. "/.local/bin/hypr-settings --wallpapers"),  { desc = "Panels | Open Wallpaper Picker" })
hl.bind(mainMod .. " + SHIFT + slash", hl.dsp.exec_cmd(home .. "/.local/bin/hypr-shortcuts"),              { desc = "Panels | Open Shortcut Cheat Sheet" })
hl.bind(mainMod .. " + V",             hl.dsp.exec_cmd(home .. "/.local/bin/hypr-spotlight --clipboard"),  { desc = "Tools | Clipboard history" })
hl.bind("CTRL + SHIFT + Escape",       hl.dsp.exec_cmd("kitty --class floating-btop --title btop -e btop"), { desc = "Tools | Open btop system monitor" })

-- Window Management
hl.bind(mainMod .. " + C",             hl.dsp.window.close(),                                            { desc = "Windows | Close active window" })
hl.bind("ALT + F4",                    hl.dsp.window.close(),                                            { desc = "Windows | Close active window (Alt+F4)" })
hl.bind("ALT + Tab",                   hl.dsp.window.cycle_next(),                                       { desc = "Windows | Cycle open windows" })
hl.bind(mainMod .. " + T",             hl.dsp.window.float({ action = "toggle" }),                       { desc = "Windows | Toggle floating mode" })
hl.bind(mainMod .. " + F",             hl.dsp.window.fullscreen(),                                       { desc = "Windows | Toggle true fullscreen" })
hl.bind(mainMod .. " + SHIFT + F",     hl.dsp.window.fullscreen({ mode = "maximized" }),                 { desc = "Windows | Toggle maximize (keep bar)" })
hl.bind(mainMod .. " + P",             hl.dsp.window.pseudo(),                                           { desc = "Windows | Toggle pseudotiling" })
hl.bind(mainMod .. " + J",             hl.dsp.layout("togglesplit"),                                     { desc = "Windows | Toggle split direction" })

-- Minimize / Hidden Drawer
hl.bind(mainMod .. " + H", function()
    local win = hl.get_active_window()
    if not win then return end
    local ws = win.workspace and win.workspace.name or ""
    if ws == "special:minimized" then
        local mon = hl.get_active_monitor()
        local target = (mon and mon.active_workspace and mon.active_workspace.id) or 1
        hl.dispatch(hl.dsp.window.move({ workspace = target, follow = true }))
        hl.dispatch(hl.dsp.workspace.toggle_special("minimized"))
    else
        hl.dispatch(hl.dsp.window.move({ workspace = "special:minimized", follow = false }))
    end
end, { desc = "Windows | Minimize or restore active window" })
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.workspace.toggle_special("minimized"),                     { desc = "Windows | Toggle minimized windows drawer" })

-- Focus, Swap & Resize
hl.bind(mainMod .. " + left",          hl.dsp.focus({ direction = "left" }),                             { desc = "Navigation | Focus window left" })
hl.bind(mainMod .. " + right",         hl.dsp.focus({ direction = "right" }),                            { desc = "Navigation | Focus window right" })
hl.bind(mainMod .. " + up",            hl.dsp.focus({ direction = "up" }),                               { desc = "Navigation | Focus window up" })
hl.bind(mainMod .. " + down",          hl.dsp.focus({ direction = "down" }),                             { desc = "Navigation | Focus window down" })

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }),                       { desc = "Windows | Swap window left" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }),                      { desc = "Windows | Swap window right" })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }),                         { desc = "Windows | Swap window up" })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }),                       { desc = "Windows | Swap window down" })

hl.bind(mainMod .. " + CTRL + left",   hl.dsp.window.resize({ x = -40, y = 0, relative = true }),        { repeating = true, desc = "Windows | Shrink width" })
hl.bind(mainMod .. " + CTRL + right",  hl.dsp.window.resize({ x = 40,  y = 0, relative = true }),        { repeating = true, desc = "Windows | Grow width" })
hl.bind(mainMod .. " + CTRL + up",     hl.dsp.window.resize({ x = 0,   y = -40, relative = true }),      { repeating = true, desc = "Windows | Shrink height" })
hl.bind(mainMod .. " + CTRL + down",   hl.dsp.window.resize({ x = 0,   y = 40, relative = true }),       { repeating = true, desc = "Windows | Grow height" })

-- Workspaces & Session
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }),                            { desc = "Workspaces | Switch to workspace " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),                      { desc = "Workspaces | Move window to workspace " .. i })
end

hl.bind(mainMod .. " + CTRL + Z",      hl.dsp.focus({ workspace = "r-1" }),                              { desc = "Workspaces | Previous workspace" })
hl.bind(mainMod .. " + CTRL + X",      hl.dsp.focus({ workspace = "r+1" }),                              { desc = "Workspaces | Next workspace" })
hl.bind(mainMod .. " + mouse_down",    hl.dsp.focus({ workspace = "e+1" }),                              { desc = "Workspaces | Scroll next workspace" })
hl.bind(mainMod .. " + mouse_up",      hl.dsp.focus({ workspace = "e-1" }),                              { desc = "Workspaces | Scroll previous workspace" })

hl.bind(mainMod .. " + L",             hl.dsp.exec_cmd("pidof hyprlock || hyprlock"),                    { desc = "Session | Lock screen" })
hl.bind(mainMod .. " + M",             hl.dsp.exec_cmd("hyprshutdown"),                                  { desc = "Session | Exit Hyprland to SDDM" })

-- Mouse Drag & Resize
hl.bind(mainMod .. " + mouse:272",     hl.dsp.window.drag(),                                             { mouse = true, desc = "Windows | Drag window with mouse" })
hl.bind(mainMod .. " + mouse:273",     hl.dsp.window.resize(),                                           { mouse = true, desc = "Windows | Resize window with mouse" })

-- Screenshots & Custom Tools
local shot_region = [[sh -c 'region=$(slurp) && grim -g "$region" - | wl-copy && notify-send "Screenshot" "Region copied to clipboard"']]
local shot_full   = [[sh -c 'mkdir -p "$HOME/Pictures/Screenshots" && file="$HOME/Pictures/Screenshots/screenshot-$(date +%Y%m%d-%H%M%S).png" && grim "$file" && wl-copy < "$file" && notify-send "Screenshot" "Saved to $file"']]

hl.bind(mainMod .. " + SHIFT + S",     hl.dsp.exec_cmd(shot_region),                                     { desc = "Tools | Screenshot region to clipboard" })
hl.bind("Print",                       hl.dsp.exec_cmd(shot_region),                                     { desc = "Tools | Screenshot region (Print)" })
hl.bind("SHIFT + Print",               hl.dsp.exec_cmd(shot_full),                                       { desc = "Tools | Fullscreen screenshot (save + copy)" })
hl.bind(mainMod .. " + CTRL + SHIFT + C", hl.dsp.exec_cmd(home .. "/.local/bin/pick-color"),             { desc = "Tools | Pick screen color (Hex)" })
hl.bind(mainMod .. " + ALT + SHIFT + R",  hl.dsp.exec_cmd(home .. "/.local/bin/read-aloud"),             { desc = "Tools | Read highlighted text aloud" })

-- Hardware Keys (Smart OSD when bar is hidden)
local osd = home .. "/.local/bin/hypr-osd "
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(osd .. "vol-up"),      { locked = true, repeating = true, desc = "Hardware | Volume up" })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(osd .. "vol-down"),    { locked = true, repeating = true, desc = "Hardware | Volume down" })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(osd .. "vol-mute"),    { locked = true, repeating = true, desc = "Hardware | Mute audio" })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd(osd .. "mic-mute"),    { locked = true, repeating = true, desc = "Hardware | Mute microphone" })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(osd .. "bright-up"),   { locked = true, repeating = true, desc = "Hardware | Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(osd .. "bright-down"), { locked = true, repeating = true, desc = "Hardware | Brightness down" })
hl.bind("Caps_Lock",             hl.dsp.exec_cmd(osd .. "caps-lock"),   { release = true, non_consuming = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true, desc = "Hardware | Next track" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, desc = "Hardware | Play or pause media" })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, desc = "Hardware | Play or pause media" })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true, desc = "Hardware | Previous track" })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Auto-floating utility windows
local float_rules = {
    { name = "float-pavucontrol", class = "^(org\\.pulseaudio\\.pavucontrol)$", size = "760 520" },
    { name = "float-blueman",     class = "^(blueman-manager)$",                size = "720 480" },
    { name = "float-nm-editor",   class = "^(nm-connection-editor)$",           size = "740 520" },
    { name = "float-nwg-look",    class = "^(nwg-look)$",                       size = "780 540" },
    { name = "float-nwg-disp",    class = "^(nwg-displays)$",                   size = "900 620" },
    { name = "float-btop",        class = "^(floating-btop)$",                  size = "980 640" },
    { name = "float-settings",    class = "^(hypr[.-]settings)$",               size = "920 650" },
    { name = "float-shortcuts",   class = "^(hypr[.-]shortcuts)$",              size = "720 560" },
}

for _, r in ipairs(float_rules) do
    hl.window_rule({
        name   = r.name,
        match  = { class = r.class },
        float  = true,
        center = true,
        size   = r.size,
    })
end

-- Per-app frosted glass rules driven by preferences.lua
if prefs.glass_enabled ~= false and type(prefs.glass_apps) == "table" then
    local act_op   = prefs.glass_opacity_active or 0.92
    local inact_op = prefs.glass_opacity_inactive or 0.88
    local op_str   = string.format("%.2f override %.2f override", act_op, inact_op)
    for idx, app_cls in ipairs(prefs.glass_apps) do
        if type(app_cls) == "string" and #app_cls > 0 then
            local escaped = app_cls:gsub("([%.%+%-%*%?%[%]%^%$%(%)%%])", "\\%1")
            hl.window_rule({
                name    = "glass-app-" .. idx,
                match   = { class = "^(" .. escaped .. ")$" },
                opacity = op_str,
            })
        end
    end
end

-- Frosted glass blur and directional slide animations on desktop overlay layers
for _, ns in ipairs({
    { name = "waybar-blur",       re = "^waybar$",                                       anim = "slide top" },
    { name = "swaync-blur",       re = "^swaync-(control-center|notification-window)$",  anim = "slide top" },
    { name = "archhub-blur",      re = "^arch-hub$",                                     anim = "slide top" },
    { name = "spotlight-blur",    re = "^hypr-spotlight$",                               anim = "popin 94%" },
    { name = "swayosd-blur",      re = "^swayosd$",                                      anim = "slide bottom" },
    { name = "hyprlauncher-blur", re = "^hyprlauncher$",                                 anim = "popin 94%" },
}) do
    hl.layer_rule({
        name         = ns.name,
        match        = { namespace = ns.re },
        blur         = true,
        ignore_alpha = 0.2,
        animation    = ns.anim,
    })
end
