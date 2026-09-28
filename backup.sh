#!/usr/bin/env bash
# =============================================================================
# Aether — Backup Script
# =============================================================================
# Creates a timestamped backup of all configuration that Aether modifies.
# Safe to run multiple times. Backups are stored in ~/aether-backups/
# =============================================================================

set -euo pipefail

BACKUP_DIR="$HOME/aether-backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_PATH="$BACKUP_DIR/$TIMESTAMP"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║       Aether — Configuration Backup      ║"
echo "╚══════════════════════════════════════════╝"
echo ""

info "Backup location: $BACKUP_PATH"
mkdir -p "$BACKUP_PATH"

# --- KDE Plasma ---
info "Backing up KDE Plasma configuration..."
mkdir -p "$BACKUP_PATH/kde"
for f in \
    "$HOME/.config/kdeglobals" \
    "$HOME/.config/kwinrc" \
    "$HOME/.config/kwinrulesrc" \
    "$HOME/.config/plasmarc" \
    "$HOME/.config/plasmashellrc" \
    "$HOME/.config/plasmanotifyrc" \
    "$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc" \
    "$HOME/.config/plasma-localerc" \
    "$HOME/.config/kcminputrc" \
    "$HOME/.config/kscreenlockerrc" \
    "$HOME/.config/breezerc" \
    "$HOME/.config/klipperrc" \
    "$HOME/.config/krunnerrc" \
    "$HOME/.config/ksmserverrc" \
    "$HOME/.config/kglobalshortcutsrc" \
    "$HOME/.config/khotkeysrc" \
    "$HOME/.config/kwinoutputconfig.json" \
; do
    if [[ -f "$f" ]]; then
        cp -a "$f" "$BACKUP_PATH/kde/$(basename "$f")"
    fi
done

# KDE look-and-feel
if [[ -d "$HOME/.local/share/plasma/look-and-feel" ]]; then
    cp -a "$HOME/.local/share/plasma/look-and-feel" "$BACKUP_PATH/kde/look-and-feel" 2>/dev/null || true
fi

# KDE color schemes
if [[ -d "$HOME/.local/share/color-schemes" ]]; then
    cp -a "$HOME/.local/share/color-schemes" "$BACKUP_PATH/kde/color-schemes" 2>/dev/null || true
fi
ok "KDE Plasma backed up"

# --- Latte Dock ---
info "Backing up Latte Dock configuration..."
mkdir -p "$BACKUP_PATH/latte"
if [[ -d "$HOME/.config/latte" ]]; then
    cp -a "$HOME/.config/latte/." "$BACKUP_PATH/latte/" 2>/dev/null || true
fi
if [[ -f "$HOME/.config/lattedockrc" ]]; then
    cp -a "$HOME/.config/lattedockrc" "$BACKUP_PATH/latte/" 2>/dev/null || true
fi
ok "Latte Dock backed up"

# --- GTK ---
info "Backing up GTK configuration..."
mkdir -p "$BACKUP_PATH/gtk"
if [[ -d "$HOME/.config/gtk-3.0" ]]; then
    cp -a "$HOME/.config/gtk-3.0" "$BACKUP_PATH/gtk/gtk-3.0" 2>/dev/null || true
fi
if [[ -d "$HOME/.config/gtk-4.0" ]]; then
    cp -a "$HOME/.config/gtk-4.0" "$BACKUP_PATH/gtk/gtk-4.0" 2>/dev/null || true
fi
if [[ -f "$HOME/.gtkrc-2.0" ]]; then
    cp -a "$HOME/.gtkrc-2.0" "$BACKUP_PATH/gtk/" 2>/dev/null || true
fi
ok "GTK backed up"

# --- Shell ---
info "Backing up shell configuration..."
mkdir -p "$BACKUP_PATH/shell"
if [[ -f "$HOME/.zshrc" ]]; then
    cp -a "$HOME/.zshrc" "$BACKUP_PATH/shell/zshrc"
fi
if [[ -f "$HOME/.p10k.zsh" ]]; then
    cp -a "$HOME/.p10k.zsh" "$BACKUP_PATH/shell/p10k.zsh"
fi
ok "Shell backed up"

# --- Terminal ---
info "Backing up terminal configuration..."
mkdir -p "$BACKUP_PATH/terminal"
if [[ -f "$HOME/.config/konsolerc" ]]; then
    cp -a "$HOME/.config/konsolerc" "$BACKUP_PATH/terminal/"
fi
if [[ -d "$HOME/.local/share/konsole" ]]; then
    cp -a "$HOME/.local/share/konsole" "$BACKUP_PATH/terminal/konsole-profiles" 2>/dev/null || true
fi
ok "Terminal backed up"

# --- Fastfetch ---
info "Backing up fastfetch configuration..."
mkdir -p "$BACKUP_PATH/fastfetch"
if [[ -d "$HOME/.config/fastfetch" ]]; then
    cp -a "$HOME/.config/fastfetch/." "$BACKUP_PATH/fastfetch/" 2>/dev/null || true
fi
ok "Fastfetch backed up"

# --- SDDM (if readable) ---
info "Backing up SDDM configuration (if accessible)..."
mkdir -p "$BACKUP_PATH/sddm"
if [[ -r "/etc/sddm.conf" ]]; then
    cp -a "/etc/sddm.conf" "$BACKUP_PATH/sddm/" 2>/dev/null || true
fi
if [[ -d "/etc/sddm.conf.d" ]]; then
    cp -a "/etc/sddm.conf.d/." "$BACKUP_PATH/sddm/conf.d/" 2>/dev/null || true
fi
ok "SDDM backed up (user-readable files only)"

# --- Kvantum ---
info "Backing up Kvantum configuration..."
mkdir -p "$BACKUP_PATH/kvantum"
if [[ -d "$HOME/.config/Kvantum" ]]; then
    cp -a "$HOME/.config/Kvantum/." "$BACKUP_PATH/kvantum/" 2>/dev/null || true
fi
ok "Kvantum backed up"

# --- Summary ---
echo ""
echo "╔══════════════════════════════════════════╗"
echo "║           Backup Complete                ║"
echo "╚══════════════════════════════════════════╝"
echo ""
info "Backup saved to: $BACKUP_PATH"
info "Total backups: $(ls -1 "$BACKUP_DIR" | wc -l)"
du -sh "$BACKUP_PATH" | awk '{print "Size: " $1}'
echo ""

# Create a symlink to the latest backup
ln -sfn "$BACKUP_PATH" "$BACKUP_DIR/latest"
info "Latest backup symlink: $BACKUP_DIR/latest"
echo ""
