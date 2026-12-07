---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"
-- hl.bind(mainMod .. " + V",  l.dsp.exec_cmd("~/.local/bin/cliphist-pick"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("omarchy-shell shell toggle omarchy.clipboard"))
hl.bind(mainMod .. " + period",
    hl.dsp.exec_cmd("omarchy-shell shell toggle omarchy.emojis"))

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("omarchy-shell shell toggle omarchy.menu"))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.window.float({ action = "toggle" }))
-- launcher: Super key alone (release bind; cancelled if another key is pressed)
hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd("pkill -x rofi || rofi -show drun"), { release = true })
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Screenshots / recording / OCR — omarchy capture pipeline
hl.bind("Print", hl.dsp.exec_cmd("omarchy-capture-screenshot"), { locked = true })
hl.bind("ALT + Print", hl.dsp.exec_cmd(
        "omarchy-capture-screenrecording --stop-recording || omarchy-menu toggle trigger.capture.screenrecord"),
    { locked = true })
hl.bind("SUPER + CTRL + Print", hl.dsp.exec_cmd("omarchy-capture-text"), { locked = true })
-- reopen last notification (= open editor for the last screenshot/recording)
hl.bind("SUPER + ALT + comma", hl.dsp.exec_cmd("omarchy-shell notifications invokeLast"))

-- Dictation (voxtype). F9 is push-to-talk, Super+Ctrl+X toggles.
-- Declared here rather than inherited from the omarchy fork because config/hypr
-- never loads default.hypr.bindings — it defines its own binds.
-- Replaces the retired scripts/voice-dictation.py, whose Ctrl+Shift+V paste
-- could not reach TUIs; voxtype types through the compositor instead.
-- Unconditional on purpose: Hyprland sandboxes os.execute (it is a function but
-- always returns nil), so a `command -v voxtype` guard can never fire here.
-- voxtype is a permanent, systemd-enabled part of the setup, and if it were ever
-- removed these binds would just fail silently rather than break the session.
hl.bind("F9", hl.dsp.exec_cmd("voxtype record start"), { locked = true })
hl.bind("F9", hl.dsp.exec_cmd("voxtype record stop"), { locked = true, release = true })
hl.bind(mainMod .. " + CTRL + X", hl.dsp.exec_cmd("voxtype record toggle"))

-- Display toggles (mirror upstream utilities.lua). The mirror + both-on
-- states are driven via omarchy-hyprland-monitor-internal[-mirror] toggles;
-- the panel's DISPLAYS rows call omarchy-display-switch for one-screen
-- switching / recovery.
hl.bind("SUPER + CTRL + D", hl.dsp.exec_cmd("omarchy-shell shell toggle omarchy.monitor"))
hl.bind("SUPER + CTRL + Delete", hl.dsp.exec_cmd("omarchy-hyprland-monitor-internal toggle"))
hl.bind("SUPER + CTRL + ALT + Delete", hl.dsp.exec_cmd("omarchy-hyprland-monitor-internal-mirror toggle"))

-- Lid close/open → clamshell (external-only) / recovery respectively
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("omarchy-system-lid-close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("omarchy-hyprland-monitor-clamshell"), { locked = true })

hl.bind("ALT + Tab", hl.dsp.window.cycle_next())
hl.bind("ALT + Tab", hl.dsp.window.bring_to_top())

-- Move focus with mainMod + Vim keys
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Move window with mainMod + SHIFT + Vim keys
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
