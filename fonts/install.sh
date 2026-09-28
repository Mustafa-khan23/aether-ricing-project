#!/usr/bin/env bash
# =============================================================================
# Aether — Font Setup & Application Script
# =============================================================================
set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info() { echo -e "${BLUE}[FONTS]${NC} $1"; }
ok()   { echo -e "${GREEN}[FONTS]${NC} $1"; }
warn() { echo -e "${YELLOW}[FONTS]${NC} $1"; }

info "Configuring typography for Aether..."

# 1. Verify fonts are available
DETECTED_FONT=$(fc-match -f "%{family}\n" Inter 2>/dev/null || true)
if [[ "$DETECTED_FONT" != "Inter" ]]; then
    warn "Inter font not detected in font cache."
    info "Attempting to refresh font cache..."
    fc-cache -f 2>/dev/null || true
    DETECTED_FONT=$(fc-match -f "%{family}\n" Inter 2>/dev/null || true)
fi

if [[ "$DETECTED_FONT" == "Inter" ]]; then
    ok "Inter font detected ($DETECTED_FONT)"
else
    warn "Inter font is missing. Install with: sudo pacman -S --needed inter-font"
fi

# 2. KDE font configuration
KWRITE="kwriteconfig6"
if ! command -v kwriteconfig6 &>/dev/null; then
    KWRITE="kwriteconfig5"
fi

info "Applying typography to KDE Plasma..."
$KWRITE --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key smallestReadableFont "Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key toolBarFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key fixed "JetBrainsMonoNL Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true

ok "KDE Plasma font settings updated"

# 3. GTK font configuration
if [[ -f "$HOME/.config/gtk-3.0/settings.ini" ]]; then
    sed -i 's/^gtk-font-name=.*/gtk-font-name=Inter, 10/' "$HOME/.config/gtk-3.0/settings.ini"
fi
if [[ -f "$HOME/.config/gtk-4.0/settings.ini" ]]; then
    sed -i 's/^gtk-font-name=.*/gtk-font-name=Inter, 10/' "$HOME/.config/gtk-4.0/settings.ini"
fi
ok "GTK font settings updated to Inter, 10"

echo ""
ok "Typography successfully configured!"
