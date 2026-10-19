-- Monitor rules — single source of truth for display profiles.
-- omarchy-display-switch applies these live (hyprctl eval) and persists only the
-- eDP-1 disable as an omarchy toggle; the base rules below re-apply on reload.

-- DP-1 (Xiaomi Mi Monitor): pinned to 120 Hz — "preferred" resolves to 165 Hz.
-- auto-right keeps it to the laptop's right in extended and lands it at 0x0
-- when the laptop panel is off (one-screen).
hl.monitor({ output = "DP-1", mode = "2560x1440@120", position = "auto-right", scale = 1 })

-- eDP-1 (Asus VivoBook panel): preferred mode, scale 2, anchored at 0x0 so the
-- laptop sits LEFT of the external in extended.
-- The internal panel is disabled at runtime by the internal-monitor-disable
-- toggle (omarchy-display-switch / omarchy-hyprland-monitor-internal), so this
-- rule is the "on" baseline that gets toggled off, never edit it to disabled.
hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 2 })

-- Catch-all: any other output (e.g. HDMI) gets preferred mode + auto placement.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })