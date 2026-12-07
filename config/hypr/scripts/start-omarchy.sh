#!/usr/bin/env bash
# Launch the omarchy Quickshell top-bar from the local quattro checkout.
# OMARCHY_PATH normally comes from the session env (hyprland.lua hl.env);
# the fallback keeps this script working standalone.
export OMARCHY_PATH="${OMARCHY_PATH:-$HOME/dotfiles/omarchy}"
# idempotent prepends: no growth when re-run with an inherited PATH
case ":$PATH:" in
  *":$OMARCHY_PATH/bin:"*) ;;
  *) export PATH="$OMARCHY_PATH/bin:$PATH" ;;
esac
# ~/.local/bin (ttfx etc.) — TTY login PATH lacks it; keep it in the
# systemd user manager env so services and spawned scripts resolve user tools
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac


# Chromium reads this to pick its WebRTC capture backend (TTY login lacks it)
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-wayland}"

# manager + D-Bus env in one call
dbus-update-activation-environment --systemd --all

# Session env must reach systemd units before they start; hypr-session.target
# is a shim because graphical-session.target refuses manual start.
systemctl --user start hypr-session.target

exec "$OMARCHY_PATH/bin/omarchy-launch-shell"
