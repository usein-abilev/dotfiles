# Dotfiles

My personal Linux configs, set up on a new machine with **GNU Stow** and `scripts/install.sh`.

![Desktop preview](preview.png)

## Configs (`config/`)

| Config       | What it does                                                                       |
| ------------ | ---------------------------------------------------------------------------------- |
| `hypr/`      | Hyprland - Wayland compositor, Lua config                                          |
| `omarchy/`   | Omarchy / Quickshell - bar, menus and custom plugins (I use it only for top-shell) |
| `nvim/`      | Neovim - Gruvbox theme, Telescope, LSP set up for Node.js/TypeScript, Go and C     |
| `tmux/`      | Tmux - **Ctrl+S** leader, vim-style pane navigation                                |
| `alacritty/` | Alacritty - terminal, gnome-like theme with SFMono Nerd Font                       |
| `rofi/`      | Rofi - app launcher (opens with **Super**)                                         |
| `systemd/`   | Systemd user units for the Hyprland session                                        |

## Other dirs

| Directory  | Purpose                                                                             |
| ---------- | ----------------------------------------------------------------------------------- |
| `scripts/` | `install.sh` and small helper scripts                                               |
| `theme/`   | Omarchy shell theme                                                                 |
| `omarchy/` | Shell fork (`usein-abilev/omarchy-shell`), cloned by `install.sh`, not tracked here |

## Installation

1. Clone the repo:

```bash
git clone git@github.com:usein-abilev/dotfiles.git ~/dotfiles && cd ~/dotfiles
```

2. Run the installer (supports apt, dnf and pacman; the full Hyprland session is Fedora only):

```bash
./scripts/install.sh
```

3. Or apply configs manually:

```bash
sudo dnf install stow   # or: sudo apt install stow / sudo pacman -S stow
git clone --depth 1 --branch v1 git@github.com:usein-abilev/omarchy-shell.git ~/dotfiles/omarchy
mkdir -p ~/.config
cd ~/dotfiles/config && stow -v -t ~/.config .
ln -s "$HOME/dotfiles/config/tmux/tmux.conf" ~/.tmux.conf
ln -s "$HOME/dotfiles/config/clang-format" ~/.clang-format
mkdir -p ~/.local/state/omarchy/current
ln -s "$HOME/dotfiles/theme" ~/.local/state/omarchy/current/theme
sudo ln -s "$HOME/dotfiles/scripts/tmux-sessionizer" /usr/local/bin/tmux-sessionizer
```

4. Restart your terminal.
