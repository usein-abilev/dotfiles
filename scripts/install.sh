#!/bin/bash

# One-shot bootstrap for these dotfiles.
# Works on apt/dnf/pacman distros; on Fedora it also installs the full
# Hyprland session and capture pipeline the Hyprland config expects.
# Safe to rerun: every step is skipped or idempotent when already done.

# Exit on error
set -e

DOTFILES_DIR="$HOME/dotfiles"
GO_VERSION="1.27.0"
# The shell is a trimmed fork of basecamp/omarchy. It lives in its own repo and
# is cloned into $DOTFILES_DIR/omarchy (gitignored here) so this repo stays
# config-only. OMARCHY_UPSTREAM_REF records the basecamp commit it was cut from.
OMARCHY_FORK="git@github.com:usein-abilev/omarchy-shell.git"
OMARCHY_PIN="v1"
OMARCHY_UPSTREAM_REF="19266119ea827a13acefe0ac223d803a186d0e88"

echo "--- Starting Setup ---"

if [[ ! -d $DOTFILES_DIR/config ]]; then
    echo "Error: $DOTFILES_DIR/config not found. Clone this repo to ~/dotfiles first." >&2
    exit 1
fi

# ---------------------------------------------------------------------------
# Package manager detection
# ---------------------------------------------------------------------------
if command -v dnf >/dev/null 2>&1; then
    PKG_MGR="dnf"
elif command -v apt-get >/dev/null 2>&1; then
    PKG_MGR="apt"
elif command -v pacman >/dev/null 2>&1; then
    PKG_MGR="pacman"
else
    echo "Error: no supported package manager found (apt/dnf/pacman)." >&2
    exit 1
fi
echo "--- Detected package manager: $PKG_MGR ---"

pkg_install() {
    case $PKG_MGR in
    dnf)    sudo dnf install -y "$@" ;;
    apt)    sudo apt-get update && sudo apt-get install -y "$@" ;;
    pacman) sudo pacman -S --needed --noconfirm "$@" ;;
    esac
}

# ---------------------------------------------------------------------------
# Base dependencies
# ---------------------------------------------------------------------------
echo "--- Installing base dependencies ---"
pkg_install zsh stow curl git jq tar gzip

# --- Oh My Zsh ---
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "--- Installing Oh My Zsh ---"
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
    echo "--- Oh My Zsh already installed ---"
fi

# Set Zsh as default shell
if [ "$SHELL" != "$(which zsh)" ]; then
    echo "--- Changing default shell to Zsh ---"
    chsh -s "$(which zsh)"
fi

# --- Neovim Nightly (v0.11+) ---
echo "--- Installing Neovim Nightly ---"
# Remove old installation if exists
if [ -d "/opt/nvim-linux-x86_64" ]; then
    sudo rm -rf /opt/nvim-linux-x86_64
fi

curl -LO https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
rm nvim-linux-x86_64.tar.gz

# --- Go (upstream tarball to /usr/local/go) ---
if "/usr/local/go/bin/go" version 2>/dev/null | grep -q "go${GO_VERSION}"; then
    echo "--- Go ${GO_VERSION} already installed ---"
else
    echo "--- Installing Go ${GO_VERSION} ---"
    curl -LO "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
    rm "go${GO_VERSION}.linux-amd64.tar.gz"
fi

# Make the fresh toolchain usable for the rest of this script
export PATH="/usr/local/go/bin:$HOME/go/bin:$PATH"
export GOPATH="$HOME/go"

# --- Volta for managing Node.js versions ---
if [ ! -d "$HOME/.volta" ]; then
    echo "--- Installing Volta ---"
    curl https://get.volta.sh | bash
else
    echo "--- Volta already installed ---"
fi

# --- Configure .zshrc (once; reruns must not duplicate the block) ---
echo "--- Updating .zshrc ---"
ZSHRC="$HOME/.zshrc"

if grep -q '# --- Custom Configuration ---' "$ZSHRC" 2>/dev/null; then
    echo "--- .zshrc already configured ---"
else
    cat <<EOT >> "$ZSHRC"

# --- Custom Configuration ---
export PATH="\$PATH:/opt/nvim-linux-x86_64/bin"
alias vi='nvim'
alias vim='nvim'
export VOLTA_HOME="\$HOME/.volta"
export PATH="\$VOLTA_HOME/bin:\$PATH"

export GOROOT=/usr/local/go
export GOPATH=\$HOME/go
export PATH=\$PATH:\$GOROOT/bin:\$GOPATH/bin

# Press Ctrl-f to fuzzy find a folder and open it as a Tmux session
bindkey -s '^f' 'tmux-sessionizer\n'

# Make nvim a primary editor for sudoedit
export EDITOR='/opt/nvim-linux-x86_64/bin/nvim'
export VISUAL='/opt/nvim-linux-x86_64/bin/nvim'
export SUDO_EDITOR='/opt/nvim-linux-x86_64/bin/nvim'
EOT
fi

# --- cliphist (clipboard manager backend, built from source with Go) ---
if command -v cliphist >/dev/null 2>&1; then
    echo "--- cliphist already installed ---"
else
    echo "--- Installing cliphist via go install ---"
    go install github.com/sentriz/cliphist@latest
fi

# ---------------------------------------------------------------------------
# Fedora: Hyprland session + capture pipeline dependencies
# ---------------------------------------------------------------------------
if [[ $PKG_MGR == dnf ]]; then
    echo "--- Fedora: enabling COPR repositories ---"
    # No-ops when already enabled
    sudo dnf copr enable -y lionheartp/Hyprland        # hyprland, hyprpicker, hyprsunset
    sudo dnf copr enable -y errornointernet/quickshell # quickshell (omarchy shell)
    sudo dnf copr enable -y arabianq/gpu-screen-recorder

    echo "--- Fedora: installing Hyprland session + capture dependencies ---"
    # libxkbcommon-utils ships xkbcli, which the bar's keyboard-layout widget
    # reads to label the layouts (EN/RU, not the ENG/RUS fallback).
    pkg_install \
        hyprland hyprpicker hyprsunset quickshell libxkbcommon-utils \
        grim slurp wl-clipboard jq \
        brightnessctl playerctl gnome-keyring wireplumber pipewire-utils \
        alacritty nautilus rofi \
        ffmpeg mpv \
        tesseract tesseract-langpack-eng tesseract-langpack-rus \
        gpu-screen-recorder \
        xdg-desktop-portal xdg-desktop-portal-gnome xdg-desktop-portal-hyprland

    # NVIDIA proprietary driver when the hardware is present
    if command -v lspci >/dev/null 2>&1 && lspci | grep -qi nvidia; then
        if ! rpm -q xorg-x11-drv-nvidia >/dev/null 2>&1; then
            echo "--- NVIDIA GPU detected: enabling RPM Fusion and installing driver ---"
            if ! rpm -q rpmfusion-nonfree-release >/dev/null 2>&1; then
                sudo dnf install -y \
                    "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
                    "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
            fi
            pkg_install xorg-x11-drv-nvidia
        else
            echo "--- NVIDIA driver already installed ---"
        fi
    fi
else
    echo "--- Skipping Hyprland session packages (Fedora-only block) ---"
fi

# --- Omarchy shell fork (exposed as OMARCHY_PATH) ---
# The fork is its own repo: the closure of what the shell, the menu and the
# keybinds invoke, with upstream's unused surface trimmed away. It is cloned
# here rather than vendored. The path matters — config/hypr/hyprland.lua,
# config/hypr/scripts/start-omarchy.sh and the /usr/bin/omarchy-dns symlink all
# resolve OMARCHY_PATH to $DOTFILES_DIR/omarchy.
if [ -d "$DOTFILES_DIR/omarchy/shell" ]; then
    echo "--- omarchy-shell fork present (pin ${OMARCHY_PIN}, upstream base ${OMARCHY_UPSTREAM_REF:0:7}) ---"
else
    echo "--- Cloning omarchy-shell fork at ${OMARCHY_PIN} ---"
    git clone --depth 1 --branch "$OMARCHY_PIN" "$OMARCHY_FORK" "$DOTFILES_DIR/omarchy"
fi

# --- Omarchy system integration ---
# bin/omarchy-dns re-execs the packaged copy at /usr/bin/omarchy-dns for
# privilege elevation (PACKAGED_PATH), and its sudoers rule matches that exact
# path. Wire both up so DNS switching from the network panel works without a
# password prompt on a fresh system.
OMARCHY_DNS_SRC="$DOTFILES_DIR/omarchy/bin/omarchy-dns"
OMARCHY_DNS_SUDOERS_SRC="$DOTFILES_DIR/omarchy/etc/sudoers.d/omarchy-dns"

if [[ -e /usr/bin/omarchy-dns ]]; then
    echo "--- /usr/bin/omarchy-dns already present ---"
elif [[ -x $OMARCHY_DNS_SRC ]]; then
    echo "--- Linking /usr/bin/omarchy-dns -> checkout ---"
    sudo ln -s "$OMARCHY_DNS_SRC" /usr/bin/omarchy-dns
else
    echo "Warning: $OMARCHY_DNS_SRC missing; skipping /usr/bin/omarchy-dns link." >&2
fi

if sudo test -f /etc/sudoers.d/omarchy-dns; then
    echo "--- /etc/sudoers.d/omarchy-dns already installed ---"
elif [[ -f $OMARCHY_DNS_SUDOERS_SRC ]]; then
    echo "--- Installing /etc/sudoers.d/omarchy-dns (passwordless Cloudflare/Google/DHCP) ---"
    staged=$(mktemp)
    cp "$OMARCHY_DNS_SUDOERS_SRC" "$staged"
    if sudo visudo -cf "$staged" >/dev/null; then
        sudo install -Dm440 -o root -g root "$staged" /etc/sudoers.d/omarchy-dns
    else
        echo "Error: refusing to install invalid sudoers rule for omarchy-dns." >&2
    fi
    rm -f "$staged"
else
    echo "Warning: $OMARCHY_DNS_SUDOERS_SRC missing; skipping sudoers install." >&2
fi

# --- Tensaku (screenshot annotation editor) ---
echo "--- Installing tensaku (compiles from source, takes a while) ---"
if ! command -v cargo >/dev/null 2>&1; then
    echo "--- Installing Rust toolchain (rustup) ---"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

if command -v tensaku >/dev/null 2>&1; then
    echo "--- tensaku already installed ---"
else
    cargo install tensaku
fi

tensaku --install-desktop
tensaku --install-omarchy-wrapper

# ---------------------------------------------------------------------------
# Stow configs into ~/.config
# ---------------------------------------------------------------------------
echo "--- Stowing dotfiles ---"
mkdir -p "$HOME/.config"
cd "$DOTFILES_DIR/config"
stow -v -t "$HOME/.config" .

# --- Home-level links (targets stow's ~/.config run cannot reach) ---
echo "--- Linking home-level configs ---"
ln -sfn "$DOTFILES_DIR/config/tmux/tmux.conf" "$HOME/.tmux.conf"

# --- Session units (Super alone opens the launcher) ---
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload 2>/dev/null || true
    systemctl --user enable super-launcher.service 2>/dev/null || true
fi

# --- Theme state ---
# Commons/Color.qml reads the palette from XDG state, and the trimmed fork ships
# no themes/ to regenerate it, so a fresh machine would come up colourless.
# Point the state dir at the tracked copy. Never touches an existing state dir.
if [ ! -e "$HOME/.local/state/omarchy/current/theme" ]; then
    echo "--- Linking omarchy theme state ---"
    mkdir -p "$HOME/.local/state/omarchy/current"
    ln -sfn "$DOTFILES_DIR/theme" "$HOME/.local/state/omarchy/current/theme"
fi

echo "--- Setup Complete! Please restart your terminal. ---"
