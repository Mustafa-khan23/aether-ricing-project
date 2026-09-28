#!/usr/bin/env bash
# =============================================================================
# Aether — Reset Component Script
# =============================================================================
# Safely resets individual components to KDE defaults.
# Usage: bash scripts/utilities/reset-component.sh <component>
# =============================================================================

set -euo pipefail

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[ OK ]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }

COMPONENT="${1:-}"

if [[ -z "$COMPONENT" ]]; then
    echo "Usage: $0 <component>"
    echo ""
    echo "Available components:"
    echo "  colors      - Reset to BreezeDark color scheme"
    echo "  fonts       - Reset to default KDE fonts"
    echo "  icons       - Reset to Breeze icons"
    echo "  cursor      - Reset to Breeze cursor"
    echo "  panel       - Remove panel (clean slate)"
    echo "  dock        - Stop and remove Latte Dock autostart"
    echo "  kwin        - Reset KWin to defaults"
    echo "  konsole     - Remove Aether Konsole profile"
    echo "  fastfetch   - Remove Aether fastfetch config"
    echo "  gtk         - Reset GTK to Breeze defaults"
    echo ""
    exit 0
fi

KWRITE="kwriteconfig6"
command -v kwriteconfig6 &>/dev/null || KWRITE="kwriteconfig5"

QDBUS="qdbus"
command -v qdbus6 &>/dev/null && QDBUS="qdbus6"

case "$COMPONENT" in
    colors)
        info "Resetting color scheme to BreezeDark..."
        plasma-apply-colorscheme BreezeDark 2>/dev/null || true
        ok "Color scheme reset"
        ;;
    fonts)
        info "Resetting fonts to Noto Sans..."
        $KWRITE --file kdeglobals --group General --key font "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
        $KWRITE --file kdeglobals --group WM --key activeFont "Noto Sans,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
        ok "Fonts reset"
        ;;
    icons)
        info "Resetting icons to breeze..."
        $KWRITE --file kdeglobals --group Icons --key Theme "breeze"
        ok "Icons reset"
        ;;
    cursor)
        info "Resetting cursor to breeze_cursors..."
        $KWRITE --file kcminputrc --group Mouse --key cursorTheme "breeze_cursors"
        plasma-apply-cursortheme breeze_cursors 2>/dev/null || true
        ok "Cursor reset"
        ;;
    panel)
        info "Removing all panels..."
        $QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
            while (panels().length > 0) { panels()[0].remove(); }
        " 2>/dev/null || true
        ok "All panels removed"
        ;;
    dock)
        info "Stopping Latte Dock and removing autostart..."
        killall latte-dock-ng 2>/dev/null || killall latte-dock 2>/dev/null || true
        rm -f "$HOME/.config/autostart/latte-dock.desktop" 2>/dev/null || true
        rm -f "$HOME/.config/autostart/org.kde.latte-dock.desktop" 2>/dev/null || true
        ok "Dock stopped and autostart removed"
        ;;
    kwin)
        info "Resetting KWin effects to defaults..."
        $KWRITE --file kwinrc --group Plugins --key blurEnabled true
        $KWRITE --file kwinrc --group Plugins --key wobblywindowsEnabled false
        $KWRITE --file kwinrc --group Plugins --key magiclampEnabled false
        $KWRITE --file kwinrc --group Plugins --key translucencyEnabled false
        $KWRITE --file kwinrc --group Compositing --key AnimationSpeed 3
        $KWRITE --file kwinrc --group Desktops --key Number 1
        $QDBUS org.kde.KWin /KWin reconfigure 2>/dev/null || true
        ok "KWin reset to defaults"
        ;;
    konsole)
        info "Removing Aether Konsole files..."
        rm -f "$HOME/.local/share/konsole/AetherDark.colorscheme" 2>/dev/null || true
        rm -f "$HOME/.local/share/konsole/Aether.profile" 2>/dev/null || true
        ok "Aether Konsole files removed"
        ;;
    fastfetch)
        info "Removing Aether fastfetch config..."
        rm -f "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null || true
        ok "Fastfetch config removed"
        ;;
    gtk)
        info "Resetting GTK to Breeze defaults..."
        if [[ -f "$HOME/.config/gtk-3.0/settings.ini" ]]; then
            sed -i 's/gtk-theme-name=.*/gtk-theme-name=Breeze/' "$HOME/.config/gtk-3.0/settings.ini"
            sed -i 's/gtk-icon-theme-name=.*/gtk-icon-theme-name=breeze/' "$HOME/.config/gtk-3.0/settings.ini"
            sed -i 's/gtk-cursor-theme-name=.*/gtk-cursor-theme-name=breeze_cursors/' "$HOME/.config/gtk-3.0/settings.ini"
            sed -i 's/gtk-font-name=.*/gtk-font-name=Noto Sans, 10/' "$HOME/.config/gtk-3.0/settings.ini"
        fi
        ok "GTK reset"
        ;;
    *)
        echo "Unknown component: $COMPONENT"
        echo "Run without arguments to see available components."
        exit 1
        ;;
esac

warn "You may need to log out and back in for changes to take full effect."
