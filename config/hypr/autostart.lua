hl.on("hyprland.start", function()
    hl.exec_cmd("hyprsunset -t 3500")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")

    -- portals: NOT started here — D-Bus/systemd activation owns them
    -- (activation env has WAYLAND_DISPLAY etc.; manual spawns raced the
    -- systemd units and left duplicate backends after Hyprland crashes)
    hl.exec_cmd("sleep 1 && dconf write /org/gnome/desktop/interface/color-scheme \"'prefer-dark'\" &")
    hl.exec_cmd(terminal)
    hl.exec_cmd("~/.config/hypr/scripts/start-omarchy.sh")
    -- (session -> systemd user manager env sync lives in start-omarchy.sh)

    -- monitor hotplug daemon: recovers clamshell/mirror toggles when a
    -- monitor is unplugged/replugged (mirrors upstream default autostart)
    hl.exec_cmd("omarchy-hyprland-monitor-watch &")

    -- boot default: one-screen external when an external monitor is present
    -- (user preference; omarchy's built-in default is extended). Polls for the
    -- dock instead of checking once: late DP enumeration used to no-op the
    -- single check and let a stale toggle pick the boot topology.
    hl.exec_cmd("omarchy-display-boot-default &")

    -- super key listener: systemd user unit bound to graphical-session.target
    -- (starts via start-omarchy.sh after the env publish, stops on shutdown)

    -- clipboard manager daemon
    hl.exec_cmd("/usr/bin/wl-paste --type text --watch ~/go/bin/cliphist store &")
    hl.exec_cmd("/usr/bin/wl-paste --type image --watch ~/go/bin/cliphist store &")

    -- voice dictation: retired. Was hold-Right-Alt -> faster-whisper ->
    -- Ctrl+Shift+V paste, which could not paste into TUIs. Replaced by
    -- voxtype (F9 hold-to-talk / Super+Ctrl+X) bound in binds.lua, which
    -- uses the compositor's own text-input path instead of a synthetic
    -- key chord. Right Alt stays free as the Compose key.
end)

hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop hypr-session.target")
    hl.exec_cmd("brightnessctl -d intel_backlight set 60")
end)
