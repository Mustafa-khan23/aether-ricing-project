#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Uninstaller Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Removes ONLY Aether-installed files and configurations.
# Does NOT delete user data, shell history, or system-wide shared dependencies.
# Offers to restore previous configurations from backup.
#
# Usage:
#   bash uninstall.sh [--dry-run]
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="${HOME}/aether-backups"

# Source shared library
# shellcheck source=scripts/lib/common.sh
if [[ -f "${SCRIPT_DIR}/scripts/lib/common.sh" ]]; then
    source "${SCRIPT_DIR}/scripts/lib/common.sh"
fi

for arg in "$@"; do
    case "$arg" in
        --dry-run|-n) DRY_RUN=1 ;;
        -y|--non-interactive) NON_INTERACTIVE=1 ;;
        --help|-h) echo "Usage: $0 [--dry-run|-n] [-y|--non-interactive]"; exit 0 ;;
    esac
done

export NON_INTERACTIVE DRY_RUN

echo ""
echo -e "${CYAN}${BOLD}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║              Aether — Uninstallation Wizard               ║${NC}"
echo -e "${CYAN}${BOLD}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

echo "This script will remove Aether-specific desktop customizations."
echo "It will NOT remove system packages or delete personal data."
echo ""
echo "Components that will be removed / reverted:"
echo "  • AetherDark color scheme from ~/.local/share/color-schemes/"
echo "  • Revert active color scheme to standard BreezeDark"
echo "  • Aether Konsole terminal profile and colorscheme"
echo "  • Aether fastfetch configuration"
echo "  • Aether additions line from ~/.zshrc"
echo "  • Latte Dock autostart entry (if created)"
echo "  • SDDM drop-in theme configuration (optional, requires sudo)"
echo ""

if ! ask_yes "Proceed with uninstallation?" "Y"; then
    echo "Cancelled."
    exit 0
fi

# 1. Color Scheme
section "Color Scheme"
COLOR_SCHEME="$HOME/.local/share/color-schemes/AetherDark.colors"
if [[ -f "$COLOR_SCHEME" ]]; then
    run_cmd rm -f "$COLOR_SCHEME"
    ok "Removed AetherDark color scheme"
fi

if command -v plasma-apply-colorscheme &>/dev/null; then
    run_cmd plasma-apply-colorscheme BreezeDark 2>/dev/null || true
    ok "Reverted active color scheme to BreezeDark"
fi

# 2. Terminal (Konsole)
section "Terminal"
for kfile in "$HOME/.local/share/konsole/AetherDark.colorscheme" "$HOME/.local/share/konsole/Aether.profile"; do
    if [[ -f "$kfile" ]]; then
        run_cmd rm -f "$kfile"
        ok "Removed $(basename "$kfile")"
    fi
done

# 3. Fastfetch
section "Fastfetch"
FASTFETCH_CONF="$HOME/.config/fastfetch/config.jsonc"
if [[ -f "$FASTFETCH_CONF" ]]; then
    # Verify it is Aether's config
    if grep -qE "(Aether|user-name@host-name)" "$FASTFETCH_CONF" 2>/dev/null; then
        run_cmd rm -f "$FASTFETCH_CONF"
        ok "Removed Aether fastfetch configuration"
    else
        info "Preserved custom fastfetch configuration"
    fi
fi

# 4. Shell (.zshrc)
section "Shell"
if [[ -f "$HOME/.zshrc" ]]; then
    if grep -q "aether.zsh" "$HOME/.zshrc" 2>/dev/null; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would remove Aether source lines from ~/.zshrc"
        else
            sed -i '/# Aether/d' "$HOME/.zshrc"
            sed -i '/aether\.zsh/d' "$HOME/.zshrc"
            ok "Removed Aether lines from ~/.zshrc"
        fi
    else
        info "No Aether configuration lines found in ~/.zshrc"
    fi
fi

# 5. Dock Autostart
section "Dock"
for dentry in "$HOME/.config/autostart/latte-dock.desktop" "$HOME/.config/autostart/org.kde.latte-dock.desktop"; do
    if [[ -f "$dentry" ]]; then
        run_cmd rm -f "$dentry"
        ok "Removed dock autostart: $(basename "$dentry")"
    fi
done

# 6. SDDM Drop-In Theme
section "SDDM Login Theme"
SDDM_DROPIN="/etc/sddm.conf.d/10-aether-theme.conf"
if [[ -f "$SDDM_DROPIN" ]]; then
    info "Found active SDDM theme drop-in: $SDDM_DROPIN"
    if ask_yes "Remove Aether SDDM theme? (requires sudo)" "Y"; then
        run_cmd sudo rm -f "$SDDM_DROPIN"
        run_cmd sudo rm -rf "/usr/share/sddm/themes/aether"
        ok "Removed Aether SDDM configuration"
    else
        info "Kept SDDM configuration intact"
    fi
else
    info "No Aether SDDM drop-in found"
fi

# 7. Restore from backup
section "Backup Restoration"
if [[ -d "$BACKUP_DIR" ]]; then
    if [[ "${NON_INTERACTIVE:-0}" -eq 0 ]] && ask_yes "Would you like to restore your pre-installation configuration from backup now?" "N"; then
        bash "${SCRIPT_DIR}/restore.sh"
    else
        info "Skipping restore. Your backups remain safe in: ${BACKUP_DIR}/"
    fi
fi

section "Uninstallation Complete"
echo -e "${GREEN}${BOLD}Aether desktop configurations have been removed.${NC}"
echo ""
warn "Log out and back in to your session for all changes to take full effect."
echo ""
