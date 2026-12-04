-- Hyprland Lua configuration ("linux retroism" + QuickShell layout)

local mainMod = "SUPER"
local terminal = "kitty"
local fileManager = "nemo"
local menu = "quickshell ipc call appLauncher_$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name') toggleAppLauncher"

-- Monitors
hl.monitor({
    output = "DP-2",
    mode = "2560x1080@200",
    position = "0x250",
    scale = 1,
})


-- Environment variables
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Core settings, input, cursor, and visual styling
hl.config({
    input = {
        kb_layout = "us,ru",
        kb_options = "grp:alt_shift_toggle",
        kb_rules = "",
        kb_variant = "",
        kb_model = "",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
        },
    },

    cursor = {
        no_hardware_cursors = true,
    },

    animations = {
        enabled = false,
    },

    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 1,
        ["col.active_border"] = "rgb(d8d8d8)",
        ["col.inactive_border"] = "rgb(9b9b9b)",
        resize_on_border = true,
        layout = "dwindle",
        allow_tearing = false,
    },

    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 2,
            render_power = 5,
            sharp = false,
            color = "rgba(0,0,0,0.85)",
            ignore_window = true,
            offset = "2 2",
            scale = 1,
        },
        blur = {
            enabled = false,
        },
    },

    dwindle = {
        pseudotile = true,
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
})

-- Startup programs
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("quickshell")
    hl.exec_cmd("hyprctl setcursor Hackneyed-24px 24")
end)

-- Application & window keybinds
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot --mode region --output-folder /tmp"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "toggle" }))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("quickshell ipc call lockscreen lock"))

-- Workspace switching (1-10) and moving windows
for i = 1, 10 do
    local key = tostring(i % 10)
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Mouse move and resize binds
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.move_interactive(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize_interactive(), { mouse = true })

-- Multimedia & brightness binds (locked + repeat)
local mediaFlags = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), mediaFlags)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), mediaFlags)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), mediaFlags)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), mediaFlags)

-- Lock submap used by Lockscreen.qml ("hyprctl dispatch submap lock" / "reset")
hl.submap("lock", function()
    -- Keep desktop binds inactive while locked; password input is handled in Lockscreen.qml.
end)

-- Layer & window rules for QuickShell components
hl.layer_rule({
    namespace = "lockscreen",
    blur = false,
    ignore_alpha = 0,
})

hl.window_rule({
    match = { class = "org.quickshell", title = "Settings" },
    float = true,
    center = true,
})
