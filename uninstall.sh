#!/usr/bin/env bash
# =============================================================================
# Aether — Uninstall Script
# =============================================================================
# Removes ONLY what Aether installed. Does NOT delete system packages
# or user data. Restores from the most recent backup if available.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/aether-backups"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()      { echo -e "${GREEN}[ OK ]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()     { echo -e "${RED}[ERR ]${NC} $1"; }
section() { echo -e "\n${CYAN}${BOLD}═══ $1 ═══${NC}\n"; }

ask_yes() {
    read -rp "$(echo -e "${YELLOW}[?]${NC} $1 (y/N): ")" REPLY
    [[ "$REPLY" =~ ^[Yy]$ ]]
}

echo ""
echo -e "${CYAN}${BOLD}"
echo "  Aether — Uninstall"
echo -e "${NC}"

echo "This script will remove Aether-specific configurations."
echo "It will NOT remove installed packages or delete your data."
echo ""
echo "The following will be removed/reverted:"
echo ""
echo "  • AetherDark color scheme from ~/.local/share/color-schemes/"
echo "  • Aether Konsole profile + color scheme"
echo "  • Aether fastfetch configuration"
echo "  • Aether source line from .zshrc"
echo "  • Latte Dock autostart entry (Aether-created)"
echo ""
echo "If a backup exists, it will be used to restore previous config."
echo ""

if ! ask_yes "Proceed with uninstallation?"; then
    echo "Cancelled."
    exit 0
fi

# ─── Remove Aether Color Scheme ─────────────────────────────────────────────
section "Color Scheme"

if [[ -f "$HOME/.local/share/color-schemes/AetherDark.colors" ]]; then
    rm "$HOME/.local/share/color-schemes/AetherDark.colors"
    ok "AetherDark color scheme removed"

    # Restore to Breeze Dark
    if command -v plasma-apply-colorscheme &>/dev/null; then
        plasma-apply-colorscheme BreezeDark 2>/dev/null || true
        ok "Color scheme reverted to BreezeDark"
    fi
else
    info "AetherDark color scheme not found (already removed?)"
fi

# ─── Remove Konsole Aether Profile ──────────────────────────────────────────
section "Terminal"

if [[ -f "$HOME/.local/share/konsole/AetherDark.colorscheme" ]]; then
    rm "$HOME/.local/share/konsole/AetherDark.colorscheme"
    ok "Konsole AetherDark color scheme removed"
fi

if [[ -f "$HOME/.local/share/konsole/Aether.profile" ]]; then
    rm "$HOME/.local/share/konsole/Aether.profile"
    ok "Konsole Aether profile removed"
fi

# ─── Remove Fastfetch Config ────────────────────────────────────────────────
section "Fastfetch"

if [[ -f "$HOME/.config/fastfetch/config.jsonc" ]]; then
    # Only remove if it's the Aether config
    if grep -q "Aether" "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null; then
        rm "$HOME/.config/fastfetch/config.jsonc"
        ok "Aether fastfetch config removed"
    else
        info "Fastfetch config doesn't appear to be Aether's — skipping"
    fi
fi

# ─── Remove Zsh Source Line ─────────────────────────────────────────────────
section "Shell"

AETHER_LINE="source ~/My-ArchScripts/shell/zsh/aether.zsh"
if [[ -f "$HOME/.zshrc" ]] && grep -qF "$AETHER_LINE" "$HOME/.zshrc"; then
    # Remove the source line and the comment above it
    sed -i '/# Aether rice additions/d' "$HOME/.zshrc"
    sed -i "\|$AETHER_LINE|d" "$HOME/.zshrc"
    # Remove trailing blank lines
    sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$HOME/.zshrc" 2>/dev/null || true
    ok "Aether source line removed from .zshrc"
else
    info "No Aether line found in .zshrc"
fi

# ─── Remove Latte Autostart ─────────────────────────────────────────────────
section "Dock"

if [[ -f "$HOME/.config/autostart/latte-dock.desktop" ]]; then
    rm "$HOME/.config/autostart/latte-dock.desktop"
    ok "Latte Dock autostart entry removed"
fi

# ─── Restore from Backup ────────────────────────────────────────────────────
section "Restore Previous Configuration"

if [[ -d "$BACKUP_DIR/latest" ]]; then
    if ask_yes "Restore your previous configuration from backup?"; then
        bash "$SCRIPT_DIR/restore.sh"
    else
        info "Skipping restore. Backup remains at: $BACKUP_DIR/"
    fi
else
    warn "No backup found. KDE defaults will be used."
    info "You may want to reset via System Settings."
fi

# ─── SDDM ───────────────────────────────────────────────────────────────────
section "SDDM Theme"

if [[ -d "/usr/share/sddm/themes/aether" ]]; then
    echo "The Aether SDDM theme is still installed (requires root to remove)."
    if ask_yes "Remove Aether SDDM theme? (requires sudo)"; then
        sudo rm -rf /usr/share/sddm/themes/aether
        if [[ -f "/etc/sddm.conf.d/aether-theme.conf" ]]; then
            sudo rm /etc/sddm.conf.d/aether-theme.conf
        fi
        # Restore previous SDDM theme from backup if available
        SDDM_BACKUP=$(ls /etc/sddm.conf.aether-backup.* 2>/dev/null | tail -1 || true)
        if [[ -n "$SDDM_BACKUP" ]]; then
            sudo cp "$SDDM_BACKUP" /etc/sddm.conf
            ok "SDDM configuration restored from backup"
        fi
        ok "Aether SDDM theme removed"
    else
        info "SDDM theme kept. Remove manually: sudo rm -rf /usr/share/sddm/themes/aether"
    fi
else
    info "Aether SDDM theme not installed"
fi

# ─── Summary ────────────────────────────────────────────────────────────────
section "Uninstall Complete"

echo "Aether-specific configurations have been removed."
echo ""
echo "Packages installed by Aether (fonts, icons, etc.) were NOT removed."
echo "To remove them manually:"
echo "  sudo pacman -Rs ttf-inter kvantum qt5ct qt6ct"
echo "  yay -Rs bibata-cursor-theme-bin"
echo ""
warn "Log out and back in for all changes to take effect."
echo ""
