#!/usr/bin/env bash
# =============================================================================
# Aether — Restore Script
# =============================================================================
# Restores configuration from a previous Aether backup.
# =============================================================================

set -euo pipefail

BACKUP_DIR="$HOME/aether-backups"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[OK]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()   { echo -e "${RED}[ERROR]${NC} $1"; }

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║       Aether — Configuration Restore     ║"
echo "╚══════════════════════════════════════════╝"
echo ""

if [[ ! -d "$BACKUP_DIR" ]]; then
    err "No backups found at $BACKUP_DIR"
    exit 1
fi

# List available backups
echo "Available backups:"
echo ""
BACKUPS=($(ls -1 "$BACKUP_DIR" | grep -v "latest" | sort -r))

if [[ ${#BACKUPS[@]} -eq 0 ]]; then
    err "No backups found."
    exit 1
fi

for i in "${!BACKUPS[@]}"; do
    SIZE=$(du -sh "$BACKUP_DIR/${BACKUPS[$i]}" 2>/dev/null | awk '{print $1}')
    echo "  [$((i+1))] ${BACKUPS[$i]}  ($SIZE)"
done

echo ""
read -rp "Select backup to restore (1-${#BACKUPS[@]}, or 'q' to quit): " CHOICE

if [[ "$CHOICE" == "q" ]]; then
    echo "Cancelled."
    exit 0
fi

if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || [[ "$CHOICE" -lt 1 ]] || [[ "$CHOICE" -gt ${#BACKUPS[@]} ]]; then
    err "Invalid selection."
    exit 1
fi

RESTORE_PATH="$BACKUP_DIR/${BACKUPS[$((CHOICE-1))]}"
info "Restoring from: $RESTORE_PATH"

echo ""
echo "This will restore the following components:"
echo ""

# Show what will be restored
[[ -d "$RESTORE_PATH/kde" ]] && echo "  • KDE Plasma configuration"
[[ -d "$RESTORE_PATH/latte" ]] && echo "  • Latte Dock configuration"
[[ -d "$RESTORE_PATH/gtk" ]] && echo "  • GTK configuration"
[[ -d "$RESTORE_PATH/shell" ]] && echo "  • Shell configuration (zsh, p10k)"
[[ -d "$RESTORE_PATH/terminal" ]] && echo "  • Terminal configuration (Konsole)"
[[ -d "$RESTORE_PATH/fastfetch" ]] && echo "  • Fastfetch configuration"
[[ -d "$RESTORE_PATH/kvantum" ]] && echo "  • Kvantum configuration"

echo ""
warn "This will OVERWRITE your current configuration with the backup."
read -rp "Continue? (y/N): " CONFIRM
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Cancelled."
    exit 0
fi

# --- Restore KDE ---
if [[ -d "$RESTORE_PATH/kde" ]]; then
    info "Restoring KDE Plasma..."
    for f in "$RESTORE_PATH/kde/"*; do
        BASENAME=$(basename "$f")
        if [[ -d "$f" ]]; then
            if [[ "$BASENAME" == "color-schemes" ]]; then
                mkdir -p "$HOME/.local/share/color-schemes"
                cp -a "$f/." "$HOME/.local/share/color-schemes/" 2>/dev/null || true
            elif [[ "$BASENAME" == "look-and-feel" ]]; then
                mkdir -p "$HOME/.local/share/plasma/look-and-feel"
                cp -a "$f/." "$HOME/.local/share/plasma/look-and-feel/" 2>/dev/null || true
            fi
        else
            cp -a "$f" "$HOME/.config/$BASENAME"
        fi
    done
    ok "KDE Plasma restored"
fi

# --- Restore Latte ---
if [[ -d "$RESTORE_PATH/latte" ]]; then
    info "Restoring Latte Dock..."
    mkdir -p "$HOME/.config/latte"
    for f in "$RESTORE_PATH/latte/"*; do
        BASENAME=$(basename "$f")
        if [[ "$BASENAME" == "lattedockrc" ]]; then
            cp -a "$f" "$HOME/.config/lattedockrc"
        else
            cp -a "$f" "$HOME/.config/latte/$BASENAME" 2>/dev/null || true
        fi
    done
    ok "Latte Dock restored"
fi

# --- Restore GTK ---
if [[ -d "$RESTORE_PATH/gtk" ]]; then
    info "Restoring GTK..."
    if [[ -d "$RESTORE_PATH/gtk/gtk-3.0" ]]; then
        cp -a "$RESTORE_PATH/gtk/gtk-3.0/." "$HOME/.config/gtk-3.0/" 2>/dev/null || true
    fi
    if [[ -d "$RESTORE_PATH/gtk/gtk-4.0" ]]; then
        cp -a "$RESTORE_PATH/gtk/gtk-4.0/." "$HOME/.config/gtk-4.0/" 2>/dev/null || true
    fi
    if [[ -f "$RESTORE_PATH/gtk/.gtkrc-2.0" ]]; then
        cp -a "$RESTORE_PATH/gtk/.gtkrc-2.0" "$HOME/.gtkrc-2.0"
    fi
    ok "GTK restored"
fi

# --- Restore Shell ---
if [[ -d "$RESTORE_PATH/shell" ]]; then
    info "Restoring shell configuration..."
    if [[ -f "$RESTORE_PATH/shell/zshrc" ]]; then
        cp -a "$RESTORE_PATH/shell/zshrc" "$HOME/.zshrc"
    fi
    if [[ -f "$RESTORE_PATH/shell/p10k.zsh" ]]; then
        cp -a "$RESTORE_PATH/shell/p10k.zsh" "$HOME/.p10k.zsh"
    fi
    ok "Shell restored"
fi

# --- Restore Terminal ---
if [[ -d "$RESTORE_PATH/terminal" ]]; then
    info "Restoring terminal configuration..."
    if [[ -f "$RESTORE_PATH/terminal/konsolerc" ]]; then
        cp -a "$RESTORE_PATH/terminal/konsolerc" "$HOME/.config/konsolerc"
    fi
    if [[ -d "$RESTORE_PATH/terminal/konsole-profiles" ]]; then
        mkdir -p "$HOME/.local/share/konsole"
        cp -a "$RESTORE_PATH/terminal/konsole-profiles/." "$HOME/.local/share/konsole/" 2>/dev/null || true
    fi
    ok "Terminal restored"
fi

# --- Restore Fastfetch ---
if [[ -d "$RESTORE_PATH/fastfetch" ]] && [[ "$(ls -A "$RESTORE_PATH/fastfetch")" ]]; then
    info "Restoring fastfetch configuration..."
    mkdir -p "$HOME/.config/fastfetch"
    cp -a "$RESTORE_PATH/fastfetch/." "$HOME/.config/fastfetch/" 2>/dev/null || true
    ok "Fastfetch restored"
fi

# --- Restore Kvantum ---
if [[ -d "$RESTORE_PATH/kvantum" ]] && [[ "$(ls -A "$RESTORE_PATH/kvantum")" ]]; then
    info "Restoring Kvantum configuration..."
    mkdir -p "$HOME/.config/Kvantum"
    cp -a "$RESTORE_PATH/kvantum/." "$HOME/.config/Kvantum/" 2>/dev/null || true
    ok "Kvantum restored"
fi

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║           Restore Complete               ║"
echo "╚══════════════════════════════════════════╝"
echo ""
warn "You may need to log out and log back in for all changes to take effect."
warn "Or run: qdbus org.kde.KWin /KWin reconfigure && plasmashell --replace &"
echo ""
