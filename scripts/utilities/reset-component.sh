#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Component Reset Utility
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Safely resets individual components to standard KDE Plasma defaults.
#
# Usage:
#   bash scripts/utilities/reset-component.sh <component>
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Source shared library
# shellcheck source=../lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

COMPONENT="${1:-}"

if [[ -z "$COMPONENT" ]]; then
    echo "Usage: $0 <component>"
    echo ""
    echo "Available components to reset:"
    echo "  colors      - Reset color scheme to BreezeDark"
    echo "  fonts       - Reset fonts to standard KDE defaults (Noto Sans)"
    echo "  icons       - Reset icons to Breeze"
    echo "  cursor      - Reset cursor to Breeze"
    echo "  panel       - Restore standard KDE Plasma default panel"
    echo "  dock        - Stop and disable Latte Dock autostart"
    echo "  kwin        - Reset KWin window effects to defaults"
    echo "  konsole     - Remove Aether Konsole profile and colors"
    echo "  kitty       - Remove Aether Kitty configuration and theme"
    echo "  ghostty     - Remove Aether Ghostty configuration and theme"
    echo "  alacritty   - Remove Aether Alacritty configuration and theme"
    echo "  zsh         - Remove Aether block from ~/.zshrc and ~/.p10k.zsh"
    echo "  tmux        - Remove Aether ~/.tmux.conf"
    echo "  fastfetch   - Remove Aether fastfetch configuration"
    echo "  gtk         - Reset GTK settings to Breeze defaults"
    echo ""
    exit 0
fi

KWRITE="$(get_kwriteconfig)"
QDBUS="$(get_qdbus)"

case "$COMPONENT" in
    colors)
        info "Resetting color scheme to BreezeDark..."
        if command -v plasma-apply-colorscheme &>/dev/null; then
            plasma-apply-colorscheme BreezeDark 2>/dev/null || true
            ok "Color scheme reset to BreezeDark"
        elif [[ -n "$KWRITE" ]]; then
            $KWRITE --file kdeglobals --group General --key ColorScheme "BreezeDark"
            ok "Color scheme key set in kdeglobals"
        fi
        ;;

    fonts)
        info "Resetting fonts to system standard (Noto Sans)..."
        if [[ -n "$KWRITE" ]]; then
            $KWRITE --file kdeglobals --group General --key font "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            $KWRITE --file kdeglobals --group General --key smallestReadableFont "Noto Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            $KWRITE --file kdeglobals --group General --key toolBarFont "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            $KWRITE --file kdeglobals --group General --key menuFont "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            $KWRITE --file kdeglobals --group General --key fixed "Hack,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            $KWRITE --file kdeglobals --group WM --key activeFont "Noto Sans,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
            ok "Fonts reset to KDE defaults"
        fi
        ;;

    icons)
        info "Resetting icon theme to breeze..."
        if [[ -n "$KWRITE" ]]; then
            $KWRITE --file kdeglobals --group Icons --key Theme "breeze"
            ok "Icons reset to breeze"
        fi
        ;;

    cursor)
        info "Resetting cursor to breeze_cursors..."
        if [[ -n "$KWRITE" ]]; then
            $KWRITE --file kcminputrc --group Mouse --key cursorTheme "breeze_cursors"
        fi
        if command -v plasma-apply-cursortheme &>/dev/null; then
            plasma-apply-cursortheme breeze_cursors 2>/dev/null || true
        fi
        ok "Cursor reset to breeze_cursors"
        ;;

    panel)
        info "Restoring default KDE Plasma panel template..."
        if [[ -z "$QDBUS" ]]; then
            err "qdbus tool not found. Cannot evaluate Plasma script."
            exit 1
        fi
        # Backup before panel reset
        local applets_conf="${HOME}/.config/plasma-org.kde.plasma.desktop-appletsrc"
        if [[ -f "$applets_conf" ]]; then
            local pbackup="${HOME}/aether-backups/panel_reset_$(date +%Y%m%d_%H%M%S)"
            mkdir -p "$pbackup"
            cp -a "$applets_conf" "${pbackup}/"
            info "Pre-reset applets backup saved to: $pbackup"
        fi
        $QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
            while (panels().length > 0) { panels()[0].remove(); }
            loadTemplate('org.kde.plasma.desktop.defaultPanel');
        " 2>/dev/null || true
        ok "Default KDE Plasma panel layout restored"
        ;;

    dock)
        info "Stopping Latte Dock and removing autostart entries..."
        killall latte-dock-ng 2>/dev/null || killall latte-dock 2>/dev/null || true
        rm -f "$HOME/.config/autostart/latte-dock.desktop" 2>/dev/null || true
        rm -f "$HOME/.config/autostart/org.kde.latte-dock.desktop" 2>/dev/null || true
        ok "Dock processes stopped and autostart removed"
        ;;

    kwin)
        info "Resetting KWin effects to defaults..."
        if [[ -n "$KWRITE" ]]; then
            $KWRITE --file kwinrc --group Plugins --key blurEnabled true
            $KWRITE --file kwinrc --group Plugins --key wobblywindowsEnabled false
            $KWRITE --file kwinrc --group Plugins --key magiclampEnabled false
            $KWRITE --file kwinrc --group Plugins --key translucencyEnabled false
            $KWRITE --file kwinrc --group Compositing --key AnimationSpeed 3
            $KWRITE --file kwinrc --group Desktops --key Number 1
        fi
        if [[ -n "$QDBUS" ]]; then
            $QDBUS org.kde.KWin /KWin reconfigure 2>/dev/null || true
        fi
        ok "KWin effects reset to defaults"
        ;;

    konsole)
        info "Removing Aether Konsole profile and colorschemes..."
        rm -f "$HOME/.local/share/konsole/AetherDark.colorscheme" 2>/dev/null || true
        rm -f "$HOME/.local/share/konsole/AetherDarkBlur.colorscheme" 2>/dev/null || true
        rm -f "$HOME/.local/share/konsole/Aether.profile" 2>/dev/null || true
        ok "Aether Konsole files removed"
        ;;

    kitty)
        info "Removing Aether Kitty configuration..."
        rm -f "$HOME/.config/kitty/aether-theme.conf" 2>/dev/null || true
        if [[ -f "$HOME/.config/kitty/kitty.conf" ]] && grep -q "Aether Ricing Project" "$HOME/.config/kitty/kitty.conf" 2>/dev/null; then
            rm -f "$HOME/.config/kitty/kitty.conf"
        fi
        ok "Aether Kitty files removed"
        ;;

    ghostty)
        info "Removing Aether Ghostty configuration..."
        rm -f "$HOME/.config/ghostty/themes/aether" 2>/dev/null || true
        if [[ -f "$HOME/.config/ghostty/config" ]] && grep -q "Aether Ricing Project" "$HOME/.config/ghostty/config" 2>/dev/null; then
            rm -f "$HOME/.config/ghostty/config"
        fi
        ok "Aether Ghostty files removed"
        ;;

    alacritty)
        info "Removing Aether Alacritty configuration..."
        rm -f "$HOME/.config/alacritty/aether.toml" 2>/dev/null || true
        if [[ -f "$HOME/.config/alacritty/alacritty.toml" ]] && grep -q "Aether Ricing Project" "$HOME/.config/alacritty/alacritty.toml" 2>/dev/null; then
            rm -f "$HOME/.config/alacritty/alacritty.toml"
        fi
        ok "Aether Alacritty files removed"
        ;;

    zsh)
        info "Removing Aether Zsh configuration..."
        rm -f "$HOME/.p10k.zsh" 2>/dev/null || true
        if [[ -f "$HOME/.zshrc" ]]; then
            if grep -q "# >>> Aether Shell Additions >>>" "$HOME/.zshrc"; then
                TMP_FILE="$(mktemp)"
                awk '
                    /# >>> Aether Shell Additions >>>/ { skipping=1; next }
                    /# <<< Aether Shell Additions <<</ { skipping=0; next }
                    !skipping { print }
                ' "$HOME/.zshrc" > "$TMP_FILE"
                mv "$TMP_FILE" "$HOME/.zshrc"
            fi
            sed -i '/# Aether/d' "$HOME/.zshrc" 2>/dev/null || true
            sed -i '/aether\.zsh/d' "$HOME/.zshrc" 2>/dev/null || true
        fi
        ok "Aether Zsh configurations removed"
        ;;

    tmux)
        info "Removing Aether tmux configuration..."
        if [[ -f "$HOME/.tmux.conf" ]] && grep -q "Aether Ricing Project" "$HOME/.tmux.conf" 2>/dev/null; then
            rm -f "$HOME/.tmux.conf"
        fi
        ok "Aether tmux configuration removed"
        ;;

    fastfetch)
        info "Removing Aether fastfetch configuration..."
        rm -f "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null || true
        ok "Fastfetch configuration removed"
        ;;

    gtk)
        info "Resetting GTK appearance settings..."
        for ini in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
            if [[ -f "$ini" ]]; then
                sed -i 's/gtk-theme-name=.*/gtk-theme-name=Breeze/' "$ini" 2>/dev/null || true
                sed -i 's/gtk-icon-theme-name=.*/gtk-icon-theme-name=breeze/' "$ini" 2>/dev/null || true
                sed -i 's/gtk-cursor-theme-name=.*/gtk-cursor-theme-name=breeze_cursors/' "$ini" 2>/dev/null || true
                sed -i 's/gtk-font-name=.*/gtk-font-name=Noto Sans, 10/' "$ini" 2>/dev/null || true
            fi
        done
        ok "GTK settings reset to defaults"
        ;;

    *)
        err "Unknown component: $COMPONENT"
        echo "Run '$0' without arguments to see available components."
        exit 1
        ;;
esac

echo ""
warn "You may need to log out and back in for all changes to take full effect."
echo ""
