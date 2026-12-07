-- Programs used across modules
terminal    = "alacritty"
fileManager = "nautilus"

------------------
---- MONITORS ----
------------------
-- Base display profiles + GDK_SCALE live in monitors.lua and are the single
-- source of truth. omarchy-* helpers persist runtime display state (e.g. the
-- internal panel disabled) as toggles that override this baseline per reload.
require("monitors")

---------------------
---- ENVIRONEMNT ----
---------------------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
-- indirect is more stable on NVIDIA 500-series drivers
hl.env("NVD_BACKEND", "indirect")
-- omarchy shell checkout (quattro branch); consumed by start-omarchy.sh,
-- bin/* helpers and keybind IPC calls
hl.env("OMARCHY_PATH", os.getenv("HOME") .. "/dotfiles/omarchy")
-- capture helpers on PATH so binds resolve omarchy-* / tensaku-edit directly
-- ~/.local/bin first: ttfx and other user tools must resolve in Hyprland-spawned
-- children (TTY login PATH lacks it, which broke omarchy-screensaver)
-- omarchy-shims next: local overrides win over the fork's bin/
-- Guarded: this block re-runs on every config load (hyprctl reload), and an
-- unguarded prepend adds another duplicate set to PATH each time.
local function prepend_path(dirs, current)
    for i = #dirs, 1, -1 do
        if not (":" .. current .. ":"):find(":" .. dirs[i] .. ":", 1, true) then
            current = dirs[i] .. ":" .. current
        end
    end
    return current
end

local home = os.getenv("HOME")
hl.env("PATH", prepend_path({
    home .. "/.local/bin",
    home .. "/dotfiles/config/hypr/scripts/omarchy-shims",
    home .. "/dotfiles/omarchy/bin",
}, os.getenv("PATH") or ""))
-- where omarchy-capture-screenshot saves; eng+rus tesseract langs for OCR
hl.env("OMARCHY_SCREENSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots")
hl.env("OMARCHY_OCR_LANGS", "eng+rus")

hl.config({
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },
})

-- keep hyprland from auto-switching to hdr
hl.config({
    render = {
        cm_auto_hdr = 0,
    },
})

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    binds = {
        drag_center_window = false,
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

hl.config({
    cursor = {
        no_hardware_cursors = true,
    },
})

hl.permission("/usr/bin/grim", "screencopy", "allow")

-----------------
---- WINDOWS ----
-----------------

hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h - 120",
    float = true,
})

-- Screenshot annotation editor; must float so tensaku sizes its own
-- window around the captured image (no fixed-size rule)
hl.window_rule({
    name   = "tensaku-editor",
    match  = { class = "dev.tensaku.Tensaku" },
    float  = true,
    center = true,
})

-- Fullscreen screensaver (omarchy apps/system.lua)
hl.window_rule({
    name       = "omarchy-screensaver",
    match      = { class = "org.omarchy.screensaver" },
    fullscreen = true,
    float      = true,
    animation  = "slide",
})

---------------
---- INPUT ----
---------------
hl.config({
    input = {
        kb_layout    = "us,ru",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "grp:alt_shift_toggle,compose:ralt",
        kb_rules     = "",

        follow_mouse = 2,
        float_switch_override_focus = 0, -- no focus change when corssing float/tiled borders

        sensitivity  = 0,

        touchpad     = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

require("autostart")
require("appearance")
require("binds")

-------------------------
---- OMARCHY TOGGLES ----
-------------------------
-- Load persistent runtime toggles written by omarchy-* helpers
-- (omarchy-display-switch, omarchy-hyprland-monitor-internal, ...).
-- Each file in $XDG_STATE_HOME/omarchy/toggles/hypr/ is a Lua snippet that
-- overrides the base monitor config above (e.g. internal-monitor-disable.lua
-- sets hl.monitor({ output = "eDP-1", disabled = true })).
-- NOTE: applied last so toggles take precedence over monitors.lua; store these
-- as state, never tracked in the dotfiles tree.
do
    local omarchy_path = os.getenv("HOME") .. "/dotfiles/omarchy"
    local state_home = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
    package.path = omarchy_path .. "/?.lua;" .. state_home .. "/?.lua;" .. package.path
    require("default.hypr.toggles")
end
