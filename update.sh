#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Update Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Pulls latest changes from Git repository and updates installed configs.
# Non-destructive: does not touch user files or re-run root SDDM installation.
#
# Usage:
#   bash update.sh [--dry-run]
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
echo -e "${CYAN}${BOLD}║                 Aether — Dotfiles Update                  ║${NC}"
echo -e "${CYAN}${BOLD}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

# 1. Pull Git updates if in repository
if [[ -d "${SCRIPT_DIR}/.git" ]]; then
    info "Checking for upstream repository updates..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would run: git pull --ff-only"
    else
        git -C "$SCRIPT_DIR" pull --ff-only 2>/dev/null && ok "Repository updated successfully" || warn "Git pull skipped or failed (uncommitted local changes?)"
    fi
fi

# 2. Re-apply Color Scheme
info "Updating color scheme..."
safe_copy "${SCRIPT_DIR}/kde/colors/AetherDark.colors" "$HOME/.local/share/color-schemes/AetherDark.colors"
if command -v plasma-apply-colorscheme &>/dev/null; then
    run_cmd plasma-apply-colorscheme AetherDark 2>/dev/null || true
fi
ok "Color scheme updated"

# 3. Re-apply Terminal Themes & Configurations
info "Updating terminal configurations..."
# Konsole
if [[ -d "$HOME/.local/share/konsole" || -f "$HOME/.config/konsolerc" ]]; then
    safe_copy "${SCRIPT_DIR}/terminal/konsole/AetherDark.colorscheme" "$HOME/.local/share/konsole/AetherDark.colorscheme"
    safe_copy "${SCRIPT_DIR}/terminal/konsole/AetherDarkBlur.colorscheme" "$HOME/.local/share/konsole/AetherDarkBlur.colorscheme"
    safe_copy "${SCRIPT_DIR}/terminal/konsole/Aether.profile" "$HOME/.local/share/konsole/Aether.profile"
    ok "Konsole themes updated"
fi

# Kitty
if [[ -d "$HOME/.config/kitty" ]]; then
    safe_copy "${SCRIPT_DIR}/terminal/kitty/aether-theme.conf" "$HOME/.config/kitty/aether-theme.conf"
    ok "Kitty theme updated"
fi

# Ghostty
if [[ -d "$HOME/.config/ghostty" ]]; then
    safe_copy "${SCRIPT_DIR}/terminal/ghostty/themes/aether" "$HOME/.config/ghostty/themes/aether"
    ok "Ghostty theme updated"
fi

# Alacritty
if [[ -d "$HOME/.config/alacritty" ]]; then
    safe_copy "${SCRIPT_DIR}/terminal/alacritty/aether.toml" "$HOME/.config/alacritty/aether.toml"
    ok "Alacritty theme updated"
fi

# 4. Re-apply Shell & CLI Tool Configurations
info "Updating shell & utility configurations..."
[[ -f "$HOME/.p10k.zsh" ]] && safe_copy "${SCRIPT_DIR}/shell/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
[[ -f "$HOME/.tmux.conf" ]] && safe_copy "${SCRIPT_DIR}/shell/tmux/tmux.conf" "$HOME/.tmux.conf"
if [[ -d "$HOME/.config/btop" ]]; then
    safe_copy "${SCRIPT_DIR}/shell/btop/aether.theme" "$HOME/.config/btop/themes/aether.theme"
fi
safe_copy "${SCRIPT_DIR}/shell/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
ok "Shell and CLI configurations updated"

# 5. Re-apply GTK Consistency Settings
info "Updating GTK settings..."
[[ -d "$HOME/.config/gtk-3.0" ]] && safe_copy "${SCRIPT_DIR}/gtk/settings/gtk3-settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
[[ -d "$HOME/.config/gtk-4.0" ]] && safe_copy "${SCRIPT_DIR}/gtk/settings/gtk4-settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
ok "GTK settings updated"

# 6. Re-apply Fonts
info "Ensuring font settings..."
if [[ -f "${SCRIPT_DIR}/fonts/install.sh" ]]; then
    bash "${SCRIPT_DIR}/fonts/install.sh" >/dev/null 2>&1 || true
fi

# 7. Reconfigure KWin
info "Reconfiguring KWin..."
QDBUS="$(get_qdbus)"
if [[ -n "$QDBUS" ]]; then
    run_cmd $QDBUS org.kde.KWin /KWin reconfigure 2>/dev/null || true
    ok "KWin effects reloaded"
fi

echo ""
echo -e "${GREEN}${BOLD}✓ Aether update complete!${NC}"
echo ""
