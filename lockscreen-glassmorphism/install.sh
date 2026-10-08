#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════
# Glassmorphism Lock Screen Installer for KDE Plasma 6
# ═══════════════════════════════════════════════════════════════════════
#
# This script installs the Glassmorphism lock screen theme by copying
# custom QML files to the system lockscreen directory.
#
# Usage:
#   ./install.sh          Install the theme
#   ./install.sh revert   Revert to original theme
#
# ═══════════════════════════════════════════════════════════════════════

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SYSTEM_LOCKSCREEN_DIR="/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen"
BACKUP_DIR="$HOME/.local/share/plasma/lockscreen-backup-glassmorphism"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

print_header() {
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${BLUE}  🔮 Glassmorphism Lock Screen - KDE Plasma 6${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}  ✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}  ⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}  ✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}  ℹ $1${NC}"
}

install_theme() {
    print_header

    echo -e "${BOLD}Installing Glassmorphism Lock Screen Theme...${NC}"
    echo ""

    # 1. Verify system directory exists
    if [ ! -d "$SYSTEM_LOCKSCREEN_DIR" ]; then
        print_error "System lockscreen directory not found: $SYSTEM_LOCKSCREEN_DIR"
        exit 1
    fi
    print_success "System lockscreen directory found"

    # 2. Create backup of original files
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$SYSTEM_LOCKSCREEN_DIR"/* "$BACKUP_DIR/" 2>/dev/null || true
        print_success "Backup created at: $BACKUP_DIR"
    else
        print_warning "Backup already exists at: $BACKUP_DIR (skipping backup)"
    fi

    # 3. Verify our source files exist
    for f in LockScreenUi.qml MainBlock.qml GlassClock.qml; do
        if [ ! -f "$SCRIPT_DIR/$f" ]; then
            print_error "Required file not found: $SCRIPT_DIR/$f"
            exit 1
        fi
    done
    print_success "All source files verified"

    # 4. Install the custom files (requires sudo)
    echo ""
    echo -e "${BOLD}Installing files (requires sudo)...${NC}"

    sudo cp "$SCRIPT_DIR/LockScreenUi.qml" "$SYSTEM_LOCKSCREEN_DIR/LockScreenUi.qml"
    print_success "Installed LockScreenUi.qml"

    sudo cp "$SCRIPT_DIR/MainBlock.qml" "$SYSTEM_LOCKSCREEN_DIR/MainBlock.qml"
    print_success "Installed MainBlock.qml"

    sudo cp "$SCRIPT_DIR/GlassClock.qml" "$SYSTEM_LOCKSCREEN_DIR/GlassClock.qml"
    print_success "Installed GlassClock.qml"

    # 5. Set proper permissions
    sudo chmod 644 "$SYSTEM_LOCKSCREEN_DIR/LockScreenUi.qml"
    sudo chmod 644 "$SYSTEM_LOCKSCREEN_DIR/MainBlock.qml"
    sudo chmod 644 "$SYSTEM_LOCKSCREEN_DIR/GlassClock.qml"
    print_success "Permissions set correctly"

    echo ""
    echo -e "${GREEN}${BOLD}  ✨ Glassmorphism theme installed successfully!${NC}"
    echo ""
    echo -e "${BLUE}  Lock your screen (Super+L) to see the new theme.${NC}"
    echo -e "${BLUE}  To revert: ${BOLD}./install.sh revert${NC}"
    echo ""
}

revert_theme() {
    print_header

    echo -e "${BOLD}Reverting to original lock screen...${NC}"
    echo ""

    if [ ! -d "$BACKUP_DIR" ]; then
        print_error "No backup found at: $BACKUP_DIR"
        print_info "Looking for timestamped backups..."
        ls -d "$HOME/.local/share/plasma/lockscreen-backup-"* 2>/dev/null || {
            print_error "No backups found at all. Cannot revert."
            exit 1
        }
        echo ""
        print_info "Please manually copy files from one of the above backup directories."
        exit 1
    fi

    echo -e "${BOLD}Restoring original files (requires sudo)...${NC}"

    # Restore original files
    sudo cp "$BACKUP_DIR/LockScreenUi.qml" "$SYSTEM_LOCKSCREEN_DIR/LockScreenUi.qml"
    print_success "Restored LockScreenUi.qml"

    sudo cp "$BACKUP_DIR/MainBlock.qml" "$SYSTEM_LOCKSCREEN_DIR/MainBlock.qml"
    print_success "Restored MainBlock.qml"

    # Remove custom GlassClock.qml (doesn't exist in original)
    if [ -f "$SYSTEM_LOCKSCREEN_DIR/GlassClock.qml" ]; then
        sudo rm "$SYSTEM_LOCKSCREEN_DIR/GlassClock.qml"
        print_success "Removed custom GlassClock.qml"
    fi

    # Restore permissions
    sudo chmod 644 "$SYSTEM_LOCKSCREEN_DIR/LockScreenUi.qml"
    sudo chmod 644 "$SYSTEM_LOCKSCREEN_DIR/MainBlock.qml"
    print_success "Permissions restored"

    echo ""
    echo -e "${GREEN}${BOLD}  ✓ Original lock screen restored successfully!${NC}"
    echo ""
}

# Main
case "${1:-install}" in
    install)
        install_theme
        ;;
    revert|restore|uninstall)
        revert_theme
        ;;
    *)
        echo "Usage: $0 [install|revert]"
        exit 1
        ;;
esac
