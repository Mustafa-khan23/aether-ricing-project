#!/usr/bin/env bash
# =============================================================================
# Aether — Panel Setup Script
# =============================================================================
# Creates a top panel from scratch for KDE Plasma 6.
# Designed to run AFTER the existing panel has been removed.
#
# Panel layout (left to right):
#   [App Launcher] [Window Title] --- [Workspace Pager] [System Tray] [Clock]
#
# This script uses plasma-apply-* and kwriteconfig6 tools to configure
# the panel programmatically via the Plasma scripting API.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${BLUE}[PANEL]${NC} $1"; }
ok()    { echo -e "${GREEN}[PANEL]${NC} $1"; }
warn()  { echo -e "${YELLOW}[PANEL]${NC} $1"; }

echo ""
info "Setting up Aether panel..."

# Create the panel via Plasma desktop scripting API
# This uses the built-in JavaScript API available via dbus
PANEL_SCRIPT=$(cat <<'JSEOF'
// Aether — Panel Configuration Script for Plasma 6
// Creates a top panel with proper widgets

// Remove any existing panels first
while (panels().length > 0) {
    panels()[0].remove();
}

// Create top panel
var topPanel = new Panel("org.kde.panel");
topPanel.location = "top";
topPanel.height = 32;
topPanel.alignment = "center";
topPanel.hiding = "none";
topPanel.lengthMode = "fill";

// Application Launcher (Kickoff)
var launcher = topPanel.addWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["General"];
launcher.writeConfig("icon", "archlinux-logo");
launcher.writeConfig("favoritesPortedToKAstats", true);

// Window Title (shows active window name)
// Note: If not available, we skip it gracefully
try {
    var windowTitle = topPanel.addWidget("org.kde.windowtitle");
    windowTitle.currentConfigGroup = ["General"];
    windowTitle.writeConfig("capitalFont", false);
    windowTitle.writeConfig("boldFont", false);
    windowTitle.writeConfig("showIcon", false);
} catch(e) {
    // Window title widget not installed, skip
}

// Spacer (pushes remaining widgets to the right)
topPanel.addWidget("org.kde.plasma.panelspacer");

// Virtual Desktop Pager
var pager = topPanel.addWidget("org.kde.plasma.pager");
pager.currentConfigGroup = ["General"];
pager.writeConfig("displayedText", "Number");
pager.writeConfig("showWindowIcons", false);

// System Tray
var systray = topPanel.addWidget("org.kde.plasma.systemtray");

// Digital Clock
var clock = topPanel.addWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "shortDate");
clock.writeConfig("use24hFormat", 2);
clock.writeConfig("showSeconds", false);
clock.writeConfig("boldText", false);
JSEOF
)

# Write the script to a temp file and execute via plasma scripting
TEMP_SCRIPT=$(mktemp /tmp/aether-panel-XXXXXX.js)
echo "$PANEL_SCRIPT" > "$TEMP_SCRIPT"

info "Applying panel configuration via Plasma scripting API..."

# Use qdbus to execute the plasma script
if command -v qdbus6 &>/dev/null; then
    QDBUS="qdbus6"
elif command -v qdbus &>/dev/null; then
    QDBUS="qdbus"
else
    warn "qdbus not found. Panel script saved to: $TEMP_SCRIPT"
    warn "Apply manually: plasma-apply-desktoptheme or through System Settings"
    exit 1
fi

# Execute via the Plasma shell scripting interface
$QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat "$TEMP_SCRIPT")" 2>/dev/null && {
    ok "Panel created successfully!"
} || {
    warn "Direct script execution failed. Trying alternative method..."
    # Alternative: write the script and let the user apply it
    FALLBACK_PATH="$PROJECT_DIR/panel/aether-panel-layout.js"
    cp "$TEMP_SCRIPT" "$FALLBACK_PATH"
    warn "Panel script saved to: $FALLBACK_PATH"
    warn "Apply with: qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \"\$(cat $FALLBACK_PATH)\""
}

rm -f "$TEMP_SCRIPT"

ok "Panel setup complete."
echo ""
