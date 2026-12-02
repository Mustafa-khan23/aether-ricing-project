#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Component Reset Utility
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Safely resets individual components to standard KDE Plasma defaults.
#
# Usage:
#   bash scripts/utilities/reset-component.sh [OPTIONS] <component>
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Source shared library
# shellcheck source=../lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

DRY_RUN="${DRY_RUN:-0}"
NON_INTERACTIVE="${NON_INTERACTIVE:-0}"
COMPONENT=""

print_usage() {
    cat << EOF
Aether Component Reset — Safely reset individual components to KDE defaults

Usage:
  bash scripts/utilities/reset-component.sh [OPTIONS] <component>

Options:
  -n, --dry-run         Preview actions without modifying files
  -y, --non-interactive Skip confirmation prompts
  -h, --help            Show this help message and exit

Available components:
  colors      - Reset color scheme to BreezeDark
  fonts       - Reset fonts to standard KDE defaults (Noto Sans)
  icons       - Reset icons to breeze
  cursor      - Reset cursor to breeze_cursors
  panel       - Restore standard KDE Plasma default panel
  dock        - Stop and disable Latte Dock autostart
  kwin        - Reset KWin window effects to defaults
  lockscreen  - Reset lockscreen wallpaper & grace defaults
  konsole     - Remove Aether Konsole profile and colors
  kitty       - Remove Aether Kitty configuration and theme
  ghostty     - Remove Aether Ghostty configuration and theme
  alacritty   - Remove Aether Alacritty configuration and theme
  zsh         - Remove Aether block from ~/.zshrc and ~/.p10k.zsh
  tmux        - Remove Aether ~/.tmux.conf
  fastfetch   - Remove Aether fastfetch configuration
  btop        - Remove Aether btop theme
  gtk         - Reset GTK settings to Breeze defaults
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=1; shift ;;
        -y|--non-interactive) NON_INTERACTIVE=1; shift ;;
        -h|--help) print_usage; exit 0 ;;
        -*)
            err "Unknown option: $1"
            print_usage
            exit 1
            ;;
        *)
            COMPONENT="$1"
            shift
            ;;
    esac
done

export DRY_RUN NON_INTERACTIVE

if [[ -z "$COMPONENT" ]]; then
    print_usage
    exit 0
fi

KWRITE="$(get_kwriteconfig)"
QDBUS="$(get_qdbus)"

case "$COMPONENT" in
    colors)
        info "Resetting color scheme to BreezeDark..."
        if command -v plasma-apply-colorscheme &>/dev/null; then
            run_cmd plasma-apply-colorscheme BreezeDark 2>/dev/null || true
            ok "Color scheme reset to BreezeDark"
        elif [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kdeglobals --group General --key ColorScheme "BreezeDark"
            ok "Color scheme key set in kdeglobals"
        fi
        ;;

    fonts)
        info "Resetting fonts to system standard (Noto Sans)..."
        if [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kdeglobals --group General --key font "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            run_cmd "$KWRITE" --file kdeglobals --group General --key smallestReadableFont "Noto Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            run_cmd "$KWRITE" --file kdeglobals --group General --key toolBarFont "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            run_cmd "$KWRITE" --file kdeglobals --group General --key menuFont "Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            run_cmd "$KWRITE" --file kdeglobals --group General --key fixed "Hack,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
            run_cmd "$KWRITE" --file kdeglobals --group WM --key activeFont "Noto Sans,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1"
            ok "Fonts reset to KDE defaults"
        fi
        ;;

    icons)
        info "Resetting icon theme to breeze..."
        if [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kdeglobals --group Icons --key Theme "breeze"
            ok "Icons reset to breeze"
        fi
        ;;

    cursor)
        info "Resetting cursor to breeze_cursors..."
        if [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kcminputrc --group Mouse --key cursorTheme "breeze_cursors"
            run_cmd "$KWRITE" --file kcminputrc --group Mouse --key cursorSize "24"
        fi
        if command -v plasma-apply-cursortheme &>/dev/null; then
            run_cmd plasma-apply-cursortheme breeze_cursors 2>/dev/null || true
        fi
        ok "Cursor reset to breeze_cursors"
        ;;

    panel)
        info "Restoring default KDE Plasma panel template..."
        if [[ -z "$QDBUS" ]]; then
            if [[ "$DRY_RUN" -eq 1 ]]; then
                info "[DRY-RUN] Would restore default KDE Plasma panel via qdbus"
                exit 0
            fi
            err "qdbus tool not found. Cannot evaluate Plasma script."
            exit 1
        fi
        applets_conf="${HOME}/.config/plasma-org.kde.plasma.desktop-appletsrc"
        if [[ -f "$applets_conf" ]]; then
            pbackup="${HOME}/aether-backups/panel_reset_$(date +%Y%m%d_%H%M%S)"
            if [[ "$DRY_RUN" -eq 1 ]]; then
                info "[DRY-RUN] Would back up $applets_conf to $pbackup"
            else
                mkdir -p "$pbackup"
                cp -a "$applets_conf" "${pbackup}/"
                info "Pre-reset applets backup saved to: $pbackup"
            fi
        fi
        run_cmd "$QDBUS" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "
            while (panels().length > 0) { panels()[0].remove(); }
            loadTemplate('org.kde.plasma.desktop.defaultPanel');
        " 2>/dev/null || true
        ok "Default KDE Plasma panel layout restored"
        ;;

    dock)
        info "Stopping Latte Dock and removing autostart entries..."
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would stop latte-dock and remove autostart entries"
        else
            killall latte-dock-ng 2>/dev/null || killall latte-dock 2>/dev/null || true
            rm -f "$HOME/.config/autostart/latte-dock.desktop" 2>/dev/null || true
            rm -f "$HOME/.config/autostart/org.kde.latte-dock.desktop" 2>/dev/null || true
        fi
        ok "Dock processes stopped and autostart removed"
        ;;

    kwin)
        info "Resetting KWin effects to defaults..."
        if [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kwinrc --group Plugins --key blurEnabled true
            run_cmd "$KWRITE" --file kwinrc --group Plugins --key wobblywindowsEnabled false
            run_cmd "$KWRITE" --file kwinrc --group Plugins --key magiclampEnabled false
            run_cmd "$KWRITE" --file kwinrc --group Plugins --key translucencyEnabled false
            run_cmd "$KWRITE" --file kwinrc --group Compositing --key AnimationSpeed 3
            run_cmd "$KWRITE" --file kwinrc --group Desktops --key Number 1
        fi
        if [[ -n "$QDBUS" ]]; then
            run_cmd "$QDBUS" org.kde.KWin /KWin reconfigure 2>/dev/null || true
        fi
        ok "KWin effects reset to defaults"
        ;;

    lockscreen)
        info "Resetting lockscreen settings to defaults..."
        if [[ -n "$KWRITE" ]]; then
            run_cmd "$KWRITE" --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image ""
        fi
        ok "Lockscreen wallpaper cleared"
        ;;

    konsole)
        info "Removing Aether Konsole profile and colorschemes..."
        run_cmd rm -f "$HOME/.local/share/konsole/AetherDark.colorscheme" \
            "$HOME/.local/share/konsole/AetherDarkBlur.colorscheme" \
            "$HOME/.local/share/konsole/Aether.profile"
        ok "Aether Konsole files removed"
        ;;

    kitty)
        info "Removing Aether Kitty configuration..."
        run_cmd rm -f "$HOME/.config/kitty/aether-theme.conf"
        if [[ -f "$HOME/.config/kitty/kitty.conf" ]] && grep -q "Aether Ricing Project" "$HOME/.config/kitty/kitty.conf" 2>/dev/null; then
            run_cmd rm -f "$HOME/.config/kitty/kitty.conf"
        fi
        ok "Aether Kitty files removed"
        ;;

    ghostty)
        info "Removing Aether Ghostty configuration..."
        run_cmd rm -f "$HOME/.config/ghostty/themes/aether"
        if [[ -f "$HOME/.config/ghostty/config" ]] && grep -q "Aether Ricing Project" "$HOME/.config/ghostty/config" 2>/dev/null; then
            run_cmd rm -f "$HOME/.config/ghostty/config"
        fi
        ok "Aether Ghostty files removed"
        ;;

    alacritty)
        info "Removing Aether Alacritty configuration..."
        run_cmd rm -f "$HOME/.config/alacritty/aether.toml"
        if [[ -f "$HOME/.config/alacritty/alacritty.toml" ]] && grep -q "Aether Ricing Project" "$HOME/.config/alacritty/alacritty.toml" 2>/dev/null; then
            run_cmd rm -f "$HOME/.config/alacritty/alacritty.toml"
        fi
        ok "Aether Alacritty files removed"
        ;;

    zsh)
        info "Removing Aether Zsh configuration..."
        if [[ -f "$HOME/.p10k.zsh" ]] && grep -q "Aether Ricing Project" "$HOME/.p10k.zsh" 2>/dev/null; then
            run_cmd rm -f "$HOME/.p10k.zsh"
        fi
        if [[ -f "$HOME/.zshrc" ]]; then
            if [[ "$DRY_RUN" -eq 1 ]]; then
                info "[DRY-RUN] Would remove Aether block from ~/.zshrc"
            else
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
        fi
        ok "Aether Zsh configurations removed"
        ;;

    tmux)
        info "Removing Aether tmux configuration..."
        if [[ -f "$HOME/.tmux.conf" ]] && grep -q "Aether Ricing Project" "$HOME/.tmux.conf" 2>/dev/null; then
            run_cmd rm -f "$HOME/.tmux.conf"
        fi
        ok "Aether tmux configuration removed"
        ;;

    fastfetch)
        info "Removing Aether fastfetch configuration..."
        if [[ -f "$HOME/.config/fastfetch/config.jsonc" ]] && grep -qE "(Aether|user-name@host-name)" "$HOME/.config/fastfetch/config.jsonc" 2>/dev/null; then
            run_cmd rm -f "$HOME/.config/fastfetch/config.jsonc"
        fi
        ok "Fastfetch configuration removed"
        ;;

    btop)
        info "Removing Aether btop theme..."
        run_cmd rm -f "$HOME/.config/btop/themes/aether.theme"
        ok "btop theme removed"
        ;;

    gtk)
        info "Resetting GTK appearance settings..."
        for ini in "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"; do
            if [[ -f "$ini" ]]; then
                if [[ "$DRY_RUN" -eq 1 ]]; then
                    info "[DRY-RUN] Would reset GTK settings in $ini"
                else
                    sed -i 's/gtk-theme-name=.*/gtk-theme-name=Breeze/' "$ini" 2>/dev/null || true
                    sed -i 's/gtk-icon-theme-name=.*/gtk-icon-theme-name=breeze/' "$ini" 2>/dev/null || true
                    sed -i 's/gtk-cursor-theme-name=.*/gtk-cursor-theme-name=breeze_cursors/' "$ini" 2>/dev/null || true
                    sed -i 's/gtk-font-name=.*/gtk-font-name=Noto Sans, 10/' "$ini" 2>/dev/null || true
                fi
            fi
        done
        ok "GTK settings reset to defaults"
        ;;

    *)
        err "Unknown component: $COMPONENT"
        echo "Run '$0 --help' to see available components."
        exit 1
        ;;
esac

echo ""
warn "You may need to log out and back in for all changes to take full effect."
echo ""
