hl.on("hyprland.start", function()
    hl.exec_cmd("hyprsunset -t 3500")

    hl.exec_cmd("sleep 1 && dconf write /org/gnome/desktop/interface/color-scheme \"'prefer-dark'\" &")
    hl.exec_cmd(terminal)
    hl.exec_cmd("~/.config/hypr/scripts/start-omarchy.sh")
    hl.exec_cmd("nm-applet &")

    -- monitor hotplug daemon: recovers clamshell/mirror toggles on replug
    hl.exec_cmd("omarchy-hyprland-monitor-watch &")

    -- boot default: external only, when one is present. Polls because late DP
    -- enumeration made a single check miss the monitor.
    hl.exec_cmd("omarchy-display-boot-default &")
end)

hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop hypr-session.target")
    hl.exec_cmd("brightnessctl -d intel_backlight set 60")
end)
