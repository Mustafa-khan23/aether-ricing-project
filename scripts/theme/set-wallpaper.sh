#!/usr/bin/env bash
# =============================================================================
# Aether — Set Wallpaper Utility
# =============================================================================
# Usage: bash scripts/theme/set-wallpaper.sh <path-to-image>
# Sets the desktop wallpaper via Plasma DBus API
# =============================================================================

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <path-to-wallpaper>"
    echo "Example: $0 wallpapers/desktop/my-wallpaper.jpg"
    exit 1
fi

WALLPAPER="$(realpath "$1")"

if [[ ! -f "$WALLPAPER" ]]; then
    echo "Error: File not found: $WALLPAPER"
    exit 1
fi

echo "Setting wallpaper to: $WALLPAPER"

# Use Plasma scripting API
QDBUS="qdbus"
command -v qdbus6 &>/dev/null && QDBUS="qdbus6"

SCRIPT="
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = 'org.kde.image';
    d.currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General'];
    d.writeConfig('Image', 'file://$WALLPAPER');
}
"

$QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$SCRIPT" 2>/dev/null && {
    echo "✓ Wallpaper set successfully"
} || {
    echo "⚠ Failed to set wallpaper via DBus. Set manually in System Settings → Wallpaper"
}
