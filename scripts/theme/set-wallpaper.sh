#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Set Desktop Wallpaper Utility
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Sets the KDE Plasma desktop wallpaper safely via the Plasma Scripting API.
#
# Usage:
#   bash scripts/theme/set-wallpaper.sh <path-to-image>
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Source shared library
# shellcheck source=../lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

if [[ $# -lt 1 ]]; then
    err "Usage: $0 <path-to-wallpaper>"
    info "Example: $0 wallpapers/desktop/default.jpg"
    exit 1
fi

WALLPAPER="$(realpath "$1" 2>/dev/null || echo "$1")"

if [[ ! -f "$WALLPAPER" ]]; then
    err "Wallpaper file not found: $WALLPAPER"
    exit 1
fi

info "Setting desktop wallpaper: $(basename "$WALLPAPER")"

QDBUS="$(get_qdbus)"
if [[ -z "$QDBUS" ]]; then
    err "qdbus tool not found. Set wallpaper manually in System Settings -> Wallpaper."
    exit 1
fi

WP_SCRIPT=$(cat <<EOF
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://${WALLPAPER}");
}
print("WALLPAPER_SUCCESS");
EOF
)

RESULT=$($QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$WP_SCRIPT" 2>/dev/null || echo "FAILED")

if [[ "$RESULT" == *"WALLPAPER_SUCCESS"* ]]; then
    ok "Wallpaper applied across all virtual desktops!"
else
    warn "Direct DBus evaluation returned: $RESULT"
    info "You can configure this wallpaper via KDE System Settings -> Wallpaper."
fi
