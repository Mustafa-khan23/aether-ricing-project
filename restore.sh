#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Safe Configuration Restore Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Restores previous configuration from an Aether timestamped backup.
# Supports full restore or granular component-level restoration.
#
# Usage:
#   bash restore.sh [--dry-run]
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
        --help|-h) echo "Usage: $0 [--dry-run|-n]"; exit 0 ;;
    esac
done

echo ""
echo -e "${CYAN}${BOLD}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║              Aether — Configuration Restore               ║${NC}"
echo -e "${CYAN}${BOLD}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

if [[ ! -d "$BACKUP_DIR" ]]; then
    err "No backup directory found at: $BACKUP_DIR"
    exit 1
fi

# Find available backups without parsing ls
BACKUPS=()
shopt -s nullglob
for dir in "${BACKUP_DIR}"/*/; do
    dir="${dir%/}"
    b_name="$(basename "$dir")"
    if [[ "$b_name" != "latest" ]]; then
        BACKUPS+=("$b_name")
    fi
done
shopt -u nullglob

if [[ ${#BACKUPS[@]} -eq 0 ]]; then
    err "No previous backups found in: $BACKUP_DIR"
    exit 1
fi

# Sort backups reverse-chronologically
IFS=$'\n' BACKUPS=($(sort -r <<<"${BACKUPS[*]}"))
unset IFS

echo "Available backups:"
echo ""
for i in "${!BACKUPS[@]}"; do
    b_path="${BACKUP_DIR}/${BACKUPS[$i]}"
    size=$(du -sh "$b_path" 2>/dev/null | cut -f1 || echo "unknown")
    echo "  [$((i+1))] ${BACKUPS[$i]}  (${size})"
done
echo ""

read -rp "$(echo -e "${YELLOW}[?]${NC} Select backup to restore (1-${#BACKUPS[@]}, or 'q' to quit): ")" CHOICE
if [[ "$CHOICE" == "q" || "$CHOICE" == "Q" ]]; then
    echo "Cancelled."
    exit 0
fi

if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || [[ "$CHOICE" -lt 1 ]] || [[ "$CHOICE" -gt ${#BACKUPS[@]} ]]; then
    err "Invalid selection."
    exit 1
fi

SELECTED_BACKUP="${BACKUPS[$((CHOICE-1))]}"
RESTORE_PATH="${BACKUP_DIR}/${SELECTED_BACKUP}"
info "Selected backup: ${RESTORE_PATH}"

# Show manifest if available
if [[ -f "${RESTORE_PATH}/manifest.txt" ]]; then
    echo ""
    echo -e "${DIM}── Manifest Preview ──${NC}"
    head -n 6 "${RESTORE_PATH}/manifest.txt"
    echo -e "${DIM}──────────────────────${NC}"
    echo ""
fi

# Prompt for restore scope
echo "Select restoration scope:"
echo "  [1] Full restore (All backed up components)"
echo "  [2] KDE Plasma & Panels only"
echo "  [3] Dock configuration only"
echo "  [4] Shell configuration (.zshrc, .p10k.zsh, tmux) only"
echo "  [5] Terminal emulators (Konsole, Kitty, Ghostty, Alacritty) only"
echo "  [6] GTK settings only"
echo "  [7] Kvantum only"
echo "  [8] Cancel"

read -rp "$(echo -e "${YELLOW}[?]${NC} Select scope [1-8] (default: 1): ")" SCOPE
SCOPE="${SCOPE:-1}"

[[ "$SCOPE" == "8" ]] && { echo "Cancelled."; exit 0; }

warn "This will overwrite current configuration files for the chosen components."
if ! ask_yes "Proceed with restoration?" "N"; then
    echo "Cancelled."
    exit 0
fi

restore_kde() {
    if [[ -d "${RESTORE_PATH}/kde" ]]; then
        info "Restoring KDE Plasma configurations..."
        mkdir -p "$HOME/.config"
        for conf in "${RESTORE_PATH}/kde"/*; do
            [[ -e "$conf" ]] || continue
            local name
            name="$(basename "$conf")"
            if [[ -d "$conf" ]]; then
                if [[ "$name" == "color-schemes" ]]; then
                    mkdir -p "$HOME/.local/share/color-schemes"
                    safe_copy "$conf/." "$HOME/.local/share/color-schemes/"
                elif [[ "$name" == "look-and-feel" ]]; then
                    mkdir -p "$HOME/.local/share/plasma/look-and-feel"
                    safe_copy "$conf/." "$HOME/.local/share/plasma/look-and-feel/"
                fi
            else
                safe_copy "$conf" "$HOME/.config/${name}"
            fi
        done
        ok "KDE Plasma restored"
    fi
}

restore_dock() {
    if [[ -d "${RESTORE_PATH}/dock" ]]; then
        info "Restoring Dock configurations..."
        if [[ -d "${RESTORE_PATH}/dock/latte" ]]; then
            mkdir -p "$HOME/.config/latte"
            safe_copy "${RESTORE_PATH}/dock/latte/." "$HOME/.config/latte/"
        fi
        if [[ -f "${RESTORE_PATH}/dock/lattedockrc" ]]; then
            safe_copy "${RESTORE_PATH}/dock/lattedockrc" "$HOME/.config/lattedockrc"
        fi
        if [[ -f "${RESTORE_PATH}/dock/latte-dock.desktop" ]]; then
            mkdir -p "$HOME/.config/autostart"
            safe_copy "${RESTORE_PATH}/dock/latte-dock.desktop" "$HOME/.config/autostart/"
        fi
        ok "Dock configuration restored"
    fi
}

restore_shell() {
    if [[ -d "${RESTORE_PATH}/shell" ]]; then
        info "Restoring shell configurations..."
        [[ -f "${RESTORE_PATH}/shell/zshrc" ]] && safe_copy "${RESTORE_PATH}/shell/zshrc" "$HOME/.zshrc"
        [[ -f "${RESTORE_PATH}/shell/.zshrc" ]] && safe_copy "${RESTORE_PATH}/shell/.zshrc" "$HOME/.zshrc"
        [[ -f "${RESTORE_PATH}/shell/p10k.zsh" ]] && safe_copy "${RESTORE_PATH}/shell/p10k.zsh" "$HOME/.p10k.zsh"
        [[ -f "${RESTORE_PATH}/shell/.p10k.zsh" ]] && safe_copy "${RESTORE_PATH}/shell/.p10k.zsh" "$HOME/.p10k.zsh"
        [[ -f "${RESTORE_PATH}/shell/tmux.conf" ]] && safe_copy "${RESTORE_PATH}/shell/tmux.conf" "$HOME/.tmux.conf"
        [[ -f "${RESTORE_PATH}/shell/.tmux.conf" ]] && safe_copy "${RESTORE_PATH}/shell/.tmux.conf" "$HOME/.tmux.conf"
        ok "Shell configuration restored"
    fi
}

restore_terminal() {
    if [[ -d "${RESTORE_PATH}/terminal" ]]; then
        info "Restoring terminal configurations..."
        # Konsole
        [[ -f "${RESTORE_PATH}/terminal/konsolerc" ]] && safe_copy "${RESTORE_PATH}/terminal/konsolerc" "$HOME/.config/konsolerc"
        [[ -f "${RESTORE_PATH}/terminal/konsole/konsolerc" ]] && safe_copy "${RESTORE_PATH}/terminal/konsole/konsolerc" "$HOME/.config/konsolerc"
        if [[ -d "${RESTORE_PATH}/terminal/konsole" ]]; then
            mkdir -p "$HOME/.local/share/konsole"
            safe_copy "${RESTORE_PATH}/terminal/konsole/." "$HOME/.local/share/konsole/"
        fi
        # Kitty
        if [[ -d "${RESTORE_PATH}/terminal/kitty" ]]; then
            mkdir -p "$HOME/.config/kitty"
            safe_copy "${RESTORE_PATH}/terminal/kitty/." "$HOME/.config/kitty/"
        fi
        # Ghostty
        if [[ -d "${RESTORE_PATH}/terminal/ghostty" ]]; then
            mkdir -p "$HOME/.config/ghostty"
            safe_copy "${RESTORE_PATH}/terminal/ghostty/." "$HOME/.config/ghostty/"
        fi
        # Alacritty
        if [[ -d "${RESTORE_PATH}/terminal/alacritty" ]]; then
            mkdir -p "$HOME/.config/alacritty"
            safe_copy "${RESTORE_PATH}/terminal/alacritty/." "$HOME/.config/alacritty/"
        fi
        ok "Terminal configurations restored"
    fi
}

restore_gtk() {
    if [[ -d "${RESTORE_PATH}/gtk" ]]; then
        info "Restoring GTK configurations..."
        if [[ -d "${RESTORE_PATH}/gtk/gtk-3.0" ]]; then
            mkdir -p "$HOME/.config/gtk-3.0"
            safe_copy "${RESTORE_PATH}/gtk/gtk-3.0/." "$HOME/.config/gtk-3.0/"
        fi
        if [[ -d "${RESTORE_PATH}/gtk/gtk-4.0" ]]; then
            mkdir -p "$HOME/.config/gtk-4.0"
            safe_copy "${RESTORE_PATH}/gtk/gtk-4.0/." "$HOME/.config/gtk-4.0/"
        fi
        [[ -f "${RESTORE_PATH}/gtk/.gtkrc-2.0" ]] && safe_copy "${RESTORE_PATH}/gtk/.gtkrc-2.0" "$HOME/.gtkrc-2.0"
        ok "GTK configuration restored"
    fi
}

restore_kvantum() {
    if [[ -d "${RESTORE_PATH}/kvantum" ]]; then
        info "Restoring Kvantum configuration..."
        mkdir -p "$HOME/.config/Kvantum"
        safe_copy "${RESTORE_PATH}/kvantum/." "$HOME/.config/Kvantum/"
        ok "Kvantum restored"
    fi
}

case "$SCOPE" in
    1)
        restore_kde
        restore_dock
        restore_gtk
        restore_shell
        restore_terminal
        restore_kvantum
        ;;
    2) restore_kde ;;
    3) restore_dock ;;
    4) restore_shell ;;
    5) restore_terminal ;;
    6) restore_gtk ;;
    7) restore_kvantum ;;
esac

echo ""
echo -e "${GREEN}${BOLD}✓ Restoration complete!${NC}"
echo ""
info "To apply restored desktop and window management settings:"
echo "  systemctl --user restart plasma-plasmashell.service"
echo "  # Or log out and log back in to your KDE session"
echo ""
