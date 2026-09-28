#!/usr/bin/env bash
# =============================================================================
# Aether — SDDM Theme Install Script
# =============================================================================
# ⚠️  THIS SCRIPT REQUIRES ROOT PRIVILEGES
# It copies the Aether SDDM theme to /usr/share/sddm/themes/
# and sets it as the active theme.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="$SCRIPT_DIR/theme/aether"
THEME_DEST="/usr/share/sddm/themes/aether"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${BLUE}[SDDM]${NC} $1"; }
ok()    { echo -e "${GREEN}[SDDM]${NC} $1"; }
warn()  { echo -e "${YELLOW}[SDDM]${NC} $1"; }
err()   { echo -e "${RED}[SDDM]${NC} $1"; }

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║       Aether — SDDM Theme Installer     ║"
echo "║                                          ║"
echo "║   ⚠️  This script requires root access    ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# Check root
if [[ "$EUID" -ne 0 ]]; then
    err "This script must be run as root (sudo)."
    info "Usage: sudo bash sddm/install.sh"
    exit 1
fi

# Check source
if [[ ! -f "$THEME_SRC/Main.qml" ]]; then
    err "Theme source not found at: $THEME_SRC"
    exit 1
fi

# Backup current SDDM config
info "Backing up current SDDM configuration..."
if [[ -f "/etc/sddm.conf" ]]; then
    cp -a "/etc/sddm.conf" "/etc/sddm.conf.aether-backup.$(date +%Y%m%d_%H%M%S)"
    ok "Backed up /etc/sddm.conf"
fi

# Show current theme
CURRENT_THEME=$(grep "^Current=" /etc/sddm.conf 2>/dev/null | cut -d= -f2 || echo "unknown")
info "Current SDDM theme: $CURRENT_THEME"

echo ""
warn "This will:"
echo "  1. Copy Aether theme to $THEME_DEST"
echo "  2. Set 'aether' as the active SDDM theme in /etc/sddm.conf"
echo ""
read -rp "Continue? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Cancelled."
    exit 0
fi

# Install theme files
info "Installing Aether SDDM theme..."
mkdir -p "$THEME_DEST"
cp -a "$THEME_SRC/." "$THEME_DEST/"
ok "Theme files copied to $THEME_DEST"

# Handle wallpaper
WALLPAPER_DIR="$SCRIPT_DIR/../wallpapers/sddm"
if [[ -d "$WALLPAPER_DIR" ]] && ls "$WALLPAPER_DIR"/*.{jpg,png} 1>/dev/null 2>&1; then
    WALLPAPER=$(ls "$WALLPAPER_DIR"/*.{jpg,png} 2>/dev/null | head -1)
    if [[ -n "$WALLPAPER" ]]; then
        cp "$WALLPAPER" "$THEME_DEST/background.jpg"
        ok "Wallpaper copied: $(basename "$WALLPAPER")"
    fi
else
    warn "No SDDM wallpaper found in wallpapers/sddm/"
    warn "Place a wallpaper there and re-run, or add manually to $THEME_DEST/background.jpg"
fi

# Set as active theme
info "Setting Aether as active SDDM theme..."
mkdir -p /etc/sddm.conf.d
cat > /etc/sddm.conf.d/aether-theme.conf <<EOF
[Theme]
Current=aether
EOF

# Also update main sddm.conf if it exists
if [[ -f "/etc/sddm.conf" ]]; then
    sed -i 's/^Current=.*/Current=aether/' /etc/sddm.conf 2>/dev/null || true
fi

ok "SDDM theme set to 'aether'"

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║       SDDM Theme Installed              ║"
echo "╚══════════════════════════════════════════╝"
echo ""
info "The Aether login screen will appear at next login."
info "To preview: sudo sddm --test-mode (if supported)"
info "To revert:  Change 'Current=aether' to 'Current=$CURRENT_THEME' in /etc/sddm.conf"
echo ""
