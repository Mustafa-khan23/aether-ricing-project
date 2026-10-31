#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Configuration Backup Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Creates a timestamped, collision-safe backup of all configuration files
# that Aether modifies. Backups are stored in ~/aether-backups/
# Safe to run multiple times without overwriting previous backups.
#
# Usage:
#   bash backup.sh [--dry-run]
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared library
# shellcheck source=scripts/lib/common.sh
if [[ -f "${SCRIPT_DIR}/scripts/lib/common.sh" ]]; then
    source "${SCRIPT_DIR}/scripts/lib/common.sh"
fi

# Parse flags
for arg in "$@"; do
    case "$arg" in
        --dry-run|-n)
            DRY_RUN=1
            ;;
        --help|-h)
            echo "Usage: $0 [--dry-run|-n]"
            exit 0
            ;;
    esac
done

echo ""
echo -e "${CYAN}${BOLD}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║              Aether — Configuration Backup                ║${NC}"
echo -e "${CYAN}${BOLD}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

SESSION_DIR="$(create_backup_session)"
info "Backup destination: ${SESSION_DIR}"

# 1. KDE Plasma Configuration
info "Backing up KDE Plasma desktop and window management settings..."
KDE_FILES=(
    "$HOME/.config/kdeglobals"
    "$HOME/.config/kwinrc"
    "$HOME/.config/kwinrulesrc"
    "$HOME/.config/plasmarc"
    "$HOME/.config/plasmashellrc"
    "$HOME/.config/plasmanotifyrc"
    "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
    "$HOME/.config/plasma-localerc"
    "$HOME/.config/kcminputrc"
    "$HOME/.config/kscreenlockerrc"
    "$HOME/.config/breezerc"
    "$HOME/.config/klipperrc"
    "$HOME/.config/krunnerrc"
    "$HOME/.config/ksmserverrc"
    "$HOME/.config/kglobalshortcutsrc"
    "$HOME/.config/khotkeysrc"
    "$HOME/.config/kwinoutputconfig.json"
)

for file in "${KDE_FILES[@]}"; do
    backup_file "$file" "$SESSION_DIR" "kde"
done

backup_dir "$HOME/.local/share/plasma/look-and-feel" "$SESSION_DIR" "kde"
backup_dir "$HOME/.local/share/color-schemes" "$SESSION_DIR" "kde"
ok "KDE Plasma backed up"

# 2. Dock Configuration (Latte & Autostart)
info "Backing up Dock configuration..."
backup_dir "$HOME/.config/latte" "$SESSION_DIR" "dock"
backup_file "$HOME/.config/lattedockrc" "$SESSION_DIR" "dock"
backup_file "$HOME/.config/autostart/latte-dock.desktop" "$SESSION_DIR" "dock"
backup_file "$HOME/.config/autostart/org.kde.latte-dock.desktop" "$SESSION_DIR" "dock"
ok "Dock configuration backed up"

# 3. GTK Settings
info "Backing up GTK appearance settings..."
backup_file "$HOME/.config/gtk-3.0/settings.ini" "$SESSION_DIR" "gtk/gtk-3.0"
backup_file "$HOME/.config/gtk-4.0/settings.ini" "$SESSION_DIR" "gtk/gtk-4.0"
backup_file "$HOME/.gtkrc-2.0" "$SESSION_DIR" "gtk"
ok "GTK configuration backed up"

# 4. Shell Configuration
info "Backing up shell initialization files..."
backup_file "$HOME/.zshrc" "$SESSION_DIR" "shell"
backup_file "$HOME/.p10k.zsh" "$SESSION_DIR" "shell"
backup_file "$HOME/.tmux.conf" "$SESSION_DIR" "shell"
ok "Shell configuration backed up"

# 5. Terminal Emulators
info "Backing up terminal configurations..."
backup_file "$HOME/.config/konsolerc" "$SESSION_DIR" "terminal/konsole"
backup_dir "$HOME/.local/share/konsole" "$SESSION_DIR" "terminal/konsole"
backup_dir "$HOME/.config/kitty" "$SESSION_DIR" "terminal/kitty"
backup_dir "$HOME/.config/ghostty" "$SESSION_DIR" "terminal/ghostty"
backup_dir "$HOME/.config/alacritty" "$SESSION_DIR" "terminal/alacritty"
ok "Terminal configurations backed up"

# 6. Fastfetch & btop
info "Backing up CLI tool configurations..."
backup_file "$HOME/.config/fastfetch/config.jsonc" "$SESSION_DIR" "fastfetch"
backup_dir "$HOME/.config/btop" "$SESSION_DIR" "btop"
ok "CLI tool configurations backed up"

# 7. Kvantum
info "Backing up Kvantum configuration..."
backup_dir "$HOME/.config/Kvantum" "$SESSION_DIR" "kvantum"
ok "Kvantum configuration backed up"

# 8. SDDM (Read-only user check)
info "Backing up SDDM settings (if readable)..."
backup_file "/etc/sddm.conf" "$SESSION_DIR" "sddm"
backup_dir "/etc/sddm.conf.d" "$SESSION_DIR" "sddm"
ok "SDDM configuration backed up (where readable)"

finalize_backup_session "$SESSION_DIR"

echo ""
echo -e "${GREEN}${BOLD}✓ Backup successfully completed!${NC}"
info "Saved to: ${SESSION_DIR}"
info "Latest symlink: ${BACKUP_BASE_DIR}/latest"
echo ""
