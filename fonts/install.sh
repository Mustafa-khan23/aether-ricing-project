#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Font Setup & Application Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Applies Aether typography (Inter UI + JetBrains Mono monospace) to KDE & GTK.
# Safe to run standalone or called by install.sh.
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Source shared library
# shellcheck source=../scripts/lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

info "Checking typography availability for Aether..."

# 1. Verify fonts are available
DETECTED_FONT=$(fc-match -f "%{family}\n" Inter 2>/dev/null || true)
if [[ "$DETECTED_FONT" != *"Inter"* ]]; then
    warn "Inter font not detected in font cache. Refreshing font cache..."
    fc-cache -f 2>/dev/null || true
    DETECTED_FONT=$(fc-match -f "%{family}\n" Inter 2>/dev/null || true)
fi

if [[ "$DETECTED_FONT" == *"Inter"* ]]; then
    ok "Inter font detected ($DETECTED_FONT)"
else
    warn "Inter font is not installed. Typography will fall back to system defaults."
    info "To install on Arch Linux: sudo pacman -S --needed inter-font"
fi

# 2. KDE font configuration
KWRITE="$(get_kwriteconfig)"
if [[ -n "$KWRITE" ]]; then
    info "Applying typography to KDE Plasma via $KWRITE..."
    $KWRITE --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    $KWRITE --file kdeglobals --group General --key smallestReadableFont "Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    $KWRITE --file kdeglobals --group General --key toolBarFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    $KWRITE --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    $KWRITE --file kdeglobals --group General --key fixed "JetBrainsMonoNL Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    $KWRITE --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
    ok "KDE Plasma font settings updated"
else
    warn "kwriteconfig tool not found. Skipping KDE Plasma font write."
fi

# 3. GTK font configuration (in-place modification if user configs exist)
for gtk_ini in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
    if [[ -f "$gtk_ini" ]]; then
        if grep -q "^gtk-font-name=" "$gtk_ini"; then
            sed -i 's/^gtk-font-name=.*/gtk-font-name=Inter, 10/' "$gtk_ini"
        else
            echo "gtk-font-name=Inter, 10" >> "$gtk_ini"
        fi
        ok "Updated GTK font in $(basename "$(dirname "$gtk_ini")")/settings.ini"
    fi
done

ok "Typography configuration finished"
