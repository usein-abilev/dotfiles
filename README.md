# Dotfiles Backup

The repo contains my personal configs for Linux to easily setup on a new machine using **GNU Stow** symlink manager and `scripts/install.sh`.

## Configs (`config/`)

| Config | What it does |
|---|---|
| `nvim/` | **Neovim** - Gruvbox theme, lazy.nvim (18 plugins), LSP (ts_ls/gopls/eslint via mason), Telescope+fzf, nvim-cmp+LuaSnip, conform.nvim formatting, fugitive+gitsigns |
| `tmux/` | **Tmux** - Ctrl+S leader, vim-style pane nav, tpm plugin manager, vim-tmux-navigator; `extended-keys` (CSI-u) so Ctrl/Shift/Alt+Enter reach TUIs |
| `alacritty/` | **Alacritty** - terminal emulator, SFMono Nerd Font 16pt, custom dark palette |
| `rofi/` | **Rofi** - launcher with custom theme (`config.rasi`, `colors.rasi`) |
| `omarchy/` | **Omarchy/Quickshell** - shell config (`shell.toml`, `shell.json` incl. the built-in keyboard-layout widget) plus custom QML plugins `usein.power` (power button) and `usein.menu-button` |
| `systemd/` | **Systemd user units** - `super-launcher.service` (Super key alone opens the app launcher) and `hypr-session.target` (session lifecycle) |
| `hypr/` | **Hyprland** - Wayland compositor, Lua config (`hyprland.lua`, `appearance.lua`, `binds.lua`, `autostart.lua`, `monitors.lua`) with Omarchy-based capture stack: smart screenshots, screen recording, OCR text extraction, Tensaku annotation editor |

## Other top-level dirs

| Dir | What it does |
|---|---|
| `theme/` | The frozen Omarchy shell theme. `Commons/Color.qml` reads the palette from `$XDG_STATE_HOME/omarchy/current/theme`, and the shell fork ships no `themes/` to regenerate it, so `install.sh` symlinks that state path here. `preview*.png` are excluded |
| `omarchy/` | **Not tracked here** — the shell fork is its own repo (`usein-abilev/omarchy-shell`), cloned by `install.sh` at pin `v1` and gitignored. See `DOTFILE_UPDATE.md` |
| `scripts/` | `install.sh` plus standalone helpers (below) |

## Hyprland capture pipeline

Screenshots, recording, and OCR run on [Omarchy](https://github.com/basecamp/omarchy)'s capture
scripts, executed from the trimmed shell fork at `~/dotfiles/omarchy` (exposed as `$OMARCHY_PATH`;
`install.sh` clones it). The annotation editor is
[Tensaku](https://github.com/jondkinney/tensaku), wired in through its `tensaku-edit` wrapper.

| Key | Action |
|---|---|
| `Print` | Smart screenshot: screen freezes, picker highlights the window/monitor under the cursor; saves PNG to `~/Pictures/Screenshots`, copies to clipboard, shows an edit toast |
| `Alt+Print` | Start/stop screen recording (`gpu-screen-recorder`, 60fps) → MP4 in `~/Videos`; a menu asks about audio sources when starting |
| `Super+Ctrl+Print` | Drag a region → OCR via tesseract (`eng+rus`) → text lands on the clipboard |
| `Super+Alt+,` | Reopen the last notification (= open the last screenshot/recording) |

Dependencies (installed by `install.sh` on Fedora): `hyprpicker grim slurp wl-clipboard jq tesseract tesseract-langpack-eng tesseract-langpack-rus gpu-screen-recorder mpv quickshell libxkbcommon-utils tensaku`.

Environment overrides live in `config/hypr/hyprland.lua`: `OMARCHY_PATH` (checkout location), `OMARCHY_SCREENSHOT_DIR` (default `~/Pictures/Screenshots`), `OMARCHY_OCR_LANGS` (default `eng+rus`).

## Standalone Scripts (`scripts/`)

| Script | Purpose |
|---|---|
| `install.sh` | One-shot setup, distro-detected (apt/dnf/pacman): base tools, Oh My Zsh, Neovim nightly, Go, Volta (Node), cliphist; on Fedora also the Hyprland session + capture dependencies (COPRs incl. gpu-screen-recorder), the omarchy shell fork clone, tensaku, stow |
| `tmux-sessionizer` | fzf + tmux: fuzzy-find dirs in `/mnt/d/dev` and `~/dotfiles`, create/attach session |
| `convert-to-h264.sh` | Batch `.mov` -> `.mp4` H.264 (CRF 18, slow, BT.709) |
| `convert-to-dnxhr.sh` | Batch `.mp4`-> `.mov` DNxHR HQ (DaVinci Resolve compatible) |
| `pdf-compress.sh` | Ghostscript `/ebook`-quality recompression: `foo.pdf` -> `foo.compressed.pdf` |

## Installation

1. Clone repo:
```bash
git clone git@github.com:usein-abilev/dotfiles.git ~/dotfiles && cd ~/dotfiles
```

2. Run the installer (detects your package manager; on Fedora it sets up the full Hyprland session + capture pipeline):
```bash
./scripts/install.sh
```

The installer also clones the omarchy shell fork to `~/dotfiles/omarchy` (pin `v1`) and wires up Omarchy's DNS provider switching for root: `/usr/bin/omarchy-dns` is linked to the checkout and the passwordless sudoers grant (`Cloudflare`/`Google`/`DHCP`) is installed from `omarchy/etc/sudoers.d/omarchy-dns`. After that, switching DNS providers from the network panel pill works without a terminal or password prompt.

3. Or apply configs manually:
```bash
sudo dnf install stow   # or: sudo apt install stow / sudo pacman -S stow
git clone --depth 1 --branch v1 git@github.com:usein-abilev/omarchy-shell.git ~/dotfiles/omarchy
mkdir -p ~/.config
cd ~/dotfiles/config && stow -v -t ~/.config .
ln -s "$HOME/dotfiles/config/tmux/tmux.conf" ~/.tmux.conf
mkdir -p ~/.local/state/omarchy/current
ln -s "$HOME/dotfiles/theme" ~/.local/state/omarchy/current/theme
sudo ln -s "$HOME/dotfiles/scripts/tmux-sessionizer" /usr/local/bin/tmux-sessionizer
```

4. Restart your terminal.
