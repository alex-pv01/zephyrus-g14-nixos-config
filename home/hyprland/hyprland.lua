-- Hyprland configuration (Lua, Hyprland >= 0.57).
--
-- Home Manager installs this as ~/.config/hypr/hyprland.lua, appended after a
-- small generated header that imports the session environment into systemd
-- (see home/hyprland/default.nix). Check edits before rebuilding with:
--   Hyprland --verify-config -c home/hyprland/hyprland.lua
--
-- API reference: https://wiki.hypr.land/Configuring/ — the editor stubs are at
-- <hyprland package>/share/hypr/stubs/hl.meta.lua (wired up via .luarc.json).

local mod      = "SUPER"
local terminal = "alacritty"
local menu     = "fuzzel"

------------------
---- MONITORS ----
------------------

-- Fallback for any output without a rule of its own.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- nwg-displays writes the real layout to ~/.config/hypr/monitors.lua (next to
-- the legacy monitors.conf). The main config is a symlink into the Nix store,
-- so point the module search path at the real config dir explicitly.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
package.path = config_home .. "/hypr/?.lua;" .. package.path

-- pcall: a missing monitors.lua is fine (fresh install); the fallback applies.
pcall(require, "monitors")

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("caelestia-shell")
    hl.exec_cmd("zephy")
    hl.exec_cmd(terminal)
end)

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        -- Kept tight: wider gaps mostly show wallpaper. gaps_out sits inside
        -- caelestia's own screen frame, so it can be small.
        gaps_in     = 2,
        gaps_out    = 4,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(f5c2e7ff)", "rgba(cba6f7ff)" }, angle = 45 },
            inactive_border = "rgba(585b70ff)",
        },

        layout = "dwindle",
    },

    decoration = {
        rounding = 10,

        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout    = "es",
        kb_variant   = "cat",
        follow_mouse = 1,

        touchpad = {
            natural_scroll = true,
        },
    },
})

---------------------
---- KEYBINDINGS ----
---------------------

-- Apps and session
hl.bind(mod .. " + Return",    hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + Q",         hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exit())
hl.bind(mod .. " + E",         hl.dsp.exec_cmd("alacritty -e yazi"))
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd("nautilus"))
hl.bind(mod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + D",         hl.dsp.exec_cmd(menu))

hl.bind(mod .. " + SHIFT + T", hl.dsp.exec_cmd("alacritty -e tmux"))
hl.bind(mod .. " + SHIFT + D", hl.dsp.exec_cmd("toggle-mode"))
hl.bind(mod .. " + N",         hl.dsp.exec_cmd("caelestia shell drawers toggle sidebar"))
hl.bind(mod .. " + SHIFT + N", hl.dsp.exec_cmd("caelestia shell notifs clear"))
hl.bind(mod .. " + B",         hl.dsp.exec_cmd("firefox"))
hl.bind(mod .. " + O",         hl.dsp.exec_cmd("obsidian"))
hl.bind(mod .. " + L",         hl.dsp.exec_cmd("loginctl lock-session"))
hl.bind(mod .. " + Z",         hl.dsp.exec_cmd("zephy talk"))
-- Hold to speak to Zephy; letting go sends what was said.
hl.bind(mod .. " + X",         hl.dsp.exec_cmd("zephy listen"))
hl.bind(mod .. " + X",         hl.dsp.exec_cmd("zephy heard"), { release = true })
hl.bind(mod .. " + SHIFT + Z", hl.dsp.exec_cmd("zephy toggle"))
hl.bind(mod .. " + ALT + Z",   hl.dsp.exec_cmd("zephy settings"))
hl.bind(mod .. " + CTRL + Z",  hl.dsp.exec_cmd("zephy pomodoro start"))
hl.bind(mod .. " + CTRL + SHIFT + Z", hl.dsp.exec_cmd("zephy pomodoro stop"))
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen())
-- Tell the client it is fullscreen while keeping it tiled ("fake fullscreen").
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle" }))
hl.bind(mod .. " + Tab",       hl.dsp.window.cycle_next())

-- Focus / move / resize with the arrow keys
local arrows = {
    left  = { x = -20, y = 0 },
    right = { x = 20,  y = 0 },
    up    = { x = 0,   y = -20 },
    down  = { x = 0,   y = 20 },
}
for dir, delta in pairs(arrows) do
    hl.bind(mod .. " + " .. dir,         hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
    hl.bind(mod .. " + CTRL + " .. dir,  hl.dsp.window.resize({ x = delta.x, y = delta.y, relative = true }))
end

-- Scratchpad
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Workspaces 1-10 (key 0 is workspace 10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through workspaces
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Screenshots: to the clipboard and to ~/Pictures/Captures de pantalla/
local shot = [[ | tee ~/Pictures/Captures\ de\ pantalla/screenshot-$(date +%Y%m%d-%H%M%S).png | wl-copy]]
hl.bind("Print",         hl.dsp.exec_cmd([[grim -g "$(slurp)" -]] .. shot)) -- region
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("grim -" .. shot))                 -- everything

-- Move/resize windows by dragging with mod + LMB/RMB
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume and brightness (work on the lock screen, repeat while held)
local held   = { locked = true, repeating = true }
local locked = { locked = true }
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), held)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 5%+"),                       held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),                       held)

-- Keyboard backlight (Fn+F2 / Fn+F3), 4 levels: off, 1, 2, 3. The keys only emit
-- events; outside GNOME nothing acts on them unless bound here.
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -d asus::kbd_backlight s 1+"), locked)
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d asus::kbd_backlight s 1-"), locked)

-- Media keys (work on the lock screen)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), locked)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"),                       locked)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"),                             locked)
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"),                         locked)
