#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Environment & Installation Health Check
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Inspects the current system, packages, and installed Aether components.
# Non-destructive and read-only.
#
# Usage:
#   bash scripts/utilities/health-check.sh
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Source shared library
# shellcheck source=../lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

echo ""
echo -e "${CYAN}${BOLD}╔═══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║               Aether — System Health Check                ║${NC}"
echo -e "${CYAN}${BOLD}╚═══════════════════════════════════════════════════════════╝${NC}"
echo ""

PASS_COUNT=0
WARN_COUNT=0

check_pass() { ok "$1"; PASS_COUNT=$((PASS_COUNT + 1)); }
check_warn() { warn "$1"; WARN_COUNT=$((WARN_COUNT + 1)); }

section "Environment"
if check_arch_linux; then
    check_pass "Arch Linux (or verified derivative) detected"
else
    check_warn "Non-Arch distribution detected (Aether targets Arch Linux + KDE Plasma 6)"
fi

PLASMA_VER="$(detect_plasma_version)"
if [[ "$PLASMA_VER" != "none" ]]; then
    check_pass "KDE Plasma detected: ${PLASMA_VER}"
else
    check_warn "KDE Plasma (plasmashell) not detected"
fi

info "Session type: $(detect_session_type)"

KWRITE="$(get_kwriteconfig)"
[[ -n "$KWRITE" ]] && check_pass "KDE config writer: ${KWRITE}" || check_warn "kwriteconfig6/kwriteconfig5 not found"

QDBUS="$(get_qdbus)"
[[ -n "$QDBUS" ]] && check_pass "Qt DBus tool: ${QDBUS}" || check_warn "qdbus6/qdbus not found"

section "Installed Aether Components"
[[ -f "$HOME/.local/share/color-schemes/AetherDark.colors" ]] \
    && check_pass "Color scheme: AetherDark installed" \
    || check_warn "Color scheme: AetherDark not installed"

if [[ -f "$HOME/.zshrc" ]] && grep -q "# >>> Aether Shell Additions >>>" "$HOME/.zshrc" 2>/dev/null; then
    check_pass "Shell: Aether bounded block present in ~/.zshrc"
else
    check_warn "Shell: Aether block not found in ~/.zshrc"
fi

[[ -f "$HOME/.p10k.zsh" ]] && check_pass "Prompt: ~/.p10k.zsh present" || check_warn "Prompt: ~/.p10k.zsh not installed"
[[ -f "$HOME/.tmux.conf" ]] && check_pass "Multiplexer: ~/.tmux.conf present" || check_warn "Multiplexer: ~/.tmux.conf not installed"
[[ -f "$HOME/.config/fastfetch/config.jsonc" ]] && check_pass "Fastfetch: config.jsonc present" || check_warn "Fastfetch: config.jsonc not installed"
[[ -f "$HOME/.config/btop/themes/aether.theme" ]] && check_pass "btop: aether.theme present" || check_warn "btop: aether.theme not installed"

for t_check in \
    "Konsole:$HOME/.local/share/konsole/Aether.profile" \
    "Kitty:$HOME/.config/kitty/aether-theme.conf" \
    "Ghostty:$HOME/.config/ghostty/themes/aether" \
    "Alacritty:$HOME/.config/alacritty/aether.toml"; do
    t_name="${t_check%%:*}"
    t_path="${t_check#*:}"
    if [[ -f "$t_path" ]]; then
        check_pass "Terminal (${t_name}): Aether theme installed"
    else
        info "Terminal (${t_name}): not configured"
    fi
done

section "Backups"
if [[ -L "$HOME/aether-backups/latest" && -d "$HOME/aether-backups/latest" ]]; then
    check_pass "Latest backup: $(readlink -f "$HOME/aether-backups/latest")"
else
    check_warn "No backup found at ~/aether-backups/latest (run: bash backup.sh)"
fi

echo ""
info "Summary: ${PASS_COUNT} passed, ${WARN_COUNT} warnings"
echo ""
