#!/usr/bin/env bash
# =============================================================================
# Aether — Dock Setup Script
# =============================================================================
# Configures Latte Dock NG for a macOS-inspired bottom dock.
# Requires: latte-dock-ng (already installed)
#
# Features:
#   - Centered bottom dock
#   - Favorite app launchers
#   - Running app indicators
#   - Hover magnification
#   - Blur/transparency background
#   - Auto-hide on fullscreen
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${BLUE}[DOCK]${NC} $1"; }
ok()    { echo -e "${GREEN}[DOCK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[DOCK]${NC} $1"; }

echo ""
info "Setting up Aether dock (Latte Dock NG)..."

# Check if latte-dock-ng is installed
if ! command -v latte-dock-ng &>/dev/null && ! pacman -Qq latte-dock-ng &>/dev/null 2>&1; then
    warn "latte-dock-ng is not installed."
    warn "Install with: yay -S latte-dock-ng"
    exit 1
fi

# Create Latte config directory
LATTE_CONFIG_DIR="$HOME/.config/latte"
mkdir -p "$LATTE_CONFIG_DIR"

# Copy the Aether layout
if [[ -f "$CONFIG_DIR/Aether.layout.latte" ]]; then
    cp "$CONFIG_DIR/Aether.layout.latte" "$LATTE_CONFIG_DIR/"
    ok "Aether dock layout copied to $LATTE_CONFIG_DIR/"
else
    warn "Aether.layout.latte not found in $CONFIG_DIR"
fi

# Configure lattedockrc for Aether defaults, preserving display connectors
cat > "$LATTE_CONFIG_DIR/../lattedockrc" <<'EOF'
[General]
currentLayout=Aether
isAvailableGeometryBroadcastedToPlasma=true
memoryUsage=0
metaPressAndHoldEnabled=true
mouseSensitivity=2

[LatteSettingsDialog]
downloadWindowSize=980,600
windowSize=1100,750

[LatteSettingsDialog][TabLayouts]
columnWidths=49,508,129,104
sortColumn=3
sortOrder=0

[PlasmaThemeExtended]
outlineWidth=1
roundness=14

[ScreenConnectors]
10=eDP-1:::0,0 1600x900

[UniversalSettings]
badges3DStyle=false
canDisableBorders=true
contextMenuActionsAlwaysShown=_layouts,_preferences,_quit_latte,_separator1,_add_latte_widgets,_add_view,_window,_kwin_zoom
inAdvancedModeForEditSettings=false
inConfigureAppletsMode=false
isAvailableGeometryBroadcastedToPlasma=true
launchers=preferred://filemanager,applications:google-chrome.desktop,applications:code.desktop,applications:org.kde.konsole.desktop,applications:Alacritty.desktop,applications:org.telegram.desktop.desktop
memoryUsage=0
metaPressAndHoldEnabled=true
mouseSensitivity=2
parabolicSpread=3
parabolicThicknessMarginInfluence=1
screenTrackerInterval=2500
showInfoWindow=true
singleModeLayoutName=Aether
userConfiguredAutostart=true
version=2
EOF

ok "Latte Dock configuration written"

# Configure Latte to autostart
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"
if [[ -f "/usr/share/applications/org.kde.latte-dock.desktop" ]]; then
    cp "/usr/share/applications/org.kde.latte-dock.desktop" "$AUTOSTART_DIR/" 2>/dev/null || true
    ok "Latte Dock set to autostart"
elif [[ -f "/usr/share/applications/latte-dock.desktop" ]]; then
    cp "/usr/share/applications/latte-dock.desktop" "$AUTOSTART_DIR/" 2>/dev/null || true
    ok "Latte Dock set to autostart"
else
    # Create a manual autostart entry
    cat > "$AUTOSTART_DIR/latte-dock.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Latte Dock
Exec=latte-dock
X-DBUS-StartupType=unique
X-KDE-autostart-phase=1
EOF
    ok "Latte Dock autostart entry created"
fi

echo ""
ok "Dock setup complete."
info "Start the dock now with: latte-dock &"
info "Or log out and back in for autostart."
echo ""
