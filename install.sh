#!/usr/bin/env bash
# Register this checkout as the Quickshell config "osu-pop".
# This only creates a symlink, it never touches the session or power state.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/osu-pop"

mkdir -p "$(dirname "$DEST")"

if [ -e "$DEST" ] && [ ! -L "$DEST" ]; then
    echo "Refusing to replace existing directory: $DEST" >&2
    echo "Move it away first, then run this script again." >&2
    exit 1
fi

ln -sfn "$ROOT" "$DEST"
echo "Installed: $DEST -> $ROOT"
echo
echo "Start the shell:"
echo "  qs -c osu-pop"
echo
echo "niri example (~/.config/niri/config.kdl):"
echo '  Mod+Space { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "toggleLauncher"; }'
echo '  Mod+Shift+S { spawn "qs" "ipc" "-c" "osu-pop" "call" "osu" "settings"; }'
echo
echo "Hyprland example (~/.config/hypr/hyprland.conf):"
echo '  bind = SUPER, SPACE, global, quickshell:osu-launcher'
echo '  bind = SUPER SHIFT, S, global, quickshell:osu-settings'
