hl.config({
    general = {
        gaps_in           = 5,
        gaps_out          = 5,

        border_size       = 1,

        col               = {
            active_border   = {
                colors = {
                    "rgba(aaaaaaff)",
                    "rgba(111111ff)"
                },
                angle = 45,
            },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border  = true,

        no_focus_fallback = true,

        allow_tearing     = false,

        layout            = "dwindle",
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow           = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur             = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global", enabled = true, speed = 1, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 1, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 1, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 1, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, bezier = "almostLinear", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.8, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.8, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 1, bezier = "quick" })

-- Remove animation from the slurp region picker used by screenshots/recording
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true, animation = "none" })

------------------------------
---- TITLE BARS ----
------------------------------
pcall(function()
    hl.plugin.load(os.getenv("HOME") .. "/.local/share/hyprbars/hyprbars.so")

    hl.plugin.hyprbars.add_button({
        bg_color = "rgb(ff5f57)",
        fg_color = "rgb(1e1e1e)",
        size     = 16,
        icon     = "✕",
        action   = "hyprctl dispatch 'hl.dsp.window.close()'",
    })
    hl.config({
        plugin = {
            hyprbars = {
                bar_height                 = 34,
                bar_color                  = "rgba(32323232)",
                bar_text_size              = 16,
                bar_text_align             = "center",
                bar_part_of_window         = true,
                bar_precedence_over_border = true,
                bar_padding                = 12,
                icon_on_hover              = true,
                on_double_click            = "hyprctl dispatch 'hl.dsp.window.fullscreen()'",
                col                        = { text = "rgba(ffffffff)" },
            },
        },
    })

    hl.window_rule({
        name = "no-hyprbars-tiled",
        match = { class = ".*" },

        ["hyprbars:no_bar"] = true,
    })

    hl.window_rule({
        name = "yes-hyprbars-terminal",
        match = { class = "^(Alacritty)$" },
        ["hyprbars:no_bar"] = false,
    })
end)
