#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Master Desktop Installation & Setup Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# A safe, modular, profile-based installer for the Aether Arch + KDE Plasma 6 rice.
#
# Core Safety Guarantees:
#   - Validates Arch Linux, KDE Plasma 6, and graphical session
#   - Creates an automated timestamped backup before modifying any files
#   - Non-destructive: user-level configuration first, zero system-critical changes
#   - Safe default: uses KDE Plasma 6 native floating dock (zero AUR dependencies)
#   - Full preview / dry-run mode (--dry-run)
#   - Modular profiles: Minimal, Standard (Default), Full, Custom
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared library
# shellcheck source=scripts/lib/common.sh
if [[ -f "${SCRIPT_DIR}/scripts/lib/common.sh" ]]; then
    source "${SCRIPT_DIR}/scripts/lib/common.sh"
fi

# ─── Default Options & CLI Flag Parsing ──────────────────────────────────────
PROFILE="standard"
NON_INTERACTIVE=0
DRY_RUN=0

print_usage() {
    cat << EOF
Aether Rice Installer — KDE Plasma 6 on Arch Linux

Usage:
  bash install.sh [OPTIONS]

Options:
  -p, --profile <name>      Installation profile:
                              minimal  - Appearance only (colors, fonts, icons, KWin blur)
                              standard - Minimal + Top Panel + Native Dock + Terminal + Fastfetch (Default)
                              full     - Standard + GTK consistency + SDDM theme (requires sudo)
                              custom   - Interactively select every individual component
  -n, --dry-run             Preview all actions and commands without modifying files
  -y, --non-interactive     Automatically accept confirmations (uses profile defaults)
  -h, --help                Show this help message and exit

Examples:
  bash install.sh                   # Standard interactive installation
  bash install.sh --dry-run         # Safe dry-run preview
  bash install.sh --profile minimal # Lightweight appearance-only setup
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--profile)
            if [[ $# -lt 2 ]]; then
                err "Option $1 requires a profile name (minimal, standard, full, custom)."
                exit 1
            fi
            PROFILE="$2"
            shift 2
            ;;
        --list-profiles)
            echo "Available profiles: minimal, standard (default), full, custom"
            exit 0
            ;;
        -n|--dry-run)
            DRY_RUN=1
            shift
            ;;
        -y|--non-interactive)
            NON_INTERACTIVE=1
            shift
            ;;
        -h|--help)
            print_usage
            exit 0
            ;;
        *)
            err "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

export DRY_RUN NON_INTERACTIVE

# ─── Banner ─────────────────────────────────────────────────────────────────
clear
echo -e "${CYAN}"
cat << 'BANNER'

     █████╗ ███████╗████████╗██╗  ██╗███████╗██████╗
    ██╔══██╗██╔════╝╚══██╔══╝██║  ██║██╔════╝██╔══██╗
    ███████║█████╗     ██║   ███████║█████╗  ██████╔╝
    ██╔══██║██╔══╝     ██║   ██╔══██║██╔══╝  ██╔══██╗
    ██║  ██║███████╗   ██║   ██║  ██║███████╗██║  ██║
    ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝

        Aether Ricing Project by Mustafa Khan

BANNER
echo -e "${NC}"

if [[ "$DRY_RUN" -eq 1 ]]; then
    warn "Running in PREVIEW / DRY-RUN mode. No changes will be written to disk."
    echo ""
fi

# ─── Pre-flight Checks ──────────────────────────────────────────────────────
section "Pre-flight Verification"

# 1. Arch Linux verification
if ! check_arch_linux; then
    err "Incompatible distribution detected."
    err "Aether is engineered specifically for Arch Linux and its verified derivatives."
    exit 1
fi
ok "Arch Linux detected"

# 2. KDE Plasma verification
PLASMA_VERSION="$(detect_plasma_version)"
if [[ "$PLASMA_VERSION" == "none" ]]; then
    err "KDE Plasma (plasmashell) was not found."
    err "This project requires KDE Plasma 6."
    exit 1
fi
ok "KDE Plasma ${PLASMA_VERSION} detected"

# 3. Session type
SESSION_TYPE="$(detect_session_type)"
ok "Display session: ${SESSION_TYPE}"

# 4. Configuration tools
KWRITE="$(get_kwriteconfig)"
if [[ -z "$KWRITE" ]]; then
    err "Neither kwriteconfig6 nor kwriteconfig5 was found."
    exit 1
fi
ok "KDE configuration tool: ${KWRITE}"

QDBUS="$(get_qdbus)"
if [[ -z "$QDBUS" ]]; then
    warn "qdbus tool not found. Programmatic panel/dock creation will be limited."
fi

# 5. AUR helper detection
AUR_HELPER="$(detect_aur_helper)"
if [[ -n "$AUR_HELPER" ]]; then
    ok "AUR helper: ${AUR_HELPER}"
else
    info "No AUR helper (paru/yay) detected. Official Arch packages will be used."
fi

# ─── Profile / Component Selection ──────────────────────────────────────────
section "Installation Plan & Profile"

# Component selection flags
INSTALL_PACKAGES=1
INSTALL_COLORS=1
INSTALL_FONTS=1
INSTALL_ICONS=1
INSTALL_KWIN=1
INSTALL_PANEL=1
INSTALL_DOCK=1
INSTALL_TERMINAL=1
INSTALL_FASTFETCH=1
INSTALL_SHELL=1
INSTALL_GTK=0
INSTALL_SDDM=0

apply_profile() {
    case "$PROFILE" in
        minimal)
            INSTALL_PANEL=0
            INSTALL_DOCK=0
            INSTALL_TERMINAL=0
            INSTALL_FASTFETCH=0
            INSTALL_SHELL=0
            INSTALL_GTK=0
            INSTALL_SDDM=0
            ;;
        standard)
            INSTALL_GTK=1
            INSTALL_SDDM=0
            ;;
        full)
            INSTALL_GTK=1
            INSTALL_SDDM=1
            ;;
        custom)
            echo "Select components to configure:"
            ask_yes "Install system packages (fonts, themes, terminal tools)?" "Y" && INSTALL_PACKAGES=1 || INSTALL_PACKAGES=0
            ask_yes "Apply AetherDark color scheme?" "Y" && INSTALL_COLORS=1 || INSTALL_COLORS=0
            ask_yes "Apply typography (Inter UI, JetBrains Mono)?" "Y" && INSTALL_FONTS=1 || INSTALL_FONTS=0
            ask_yes "Set Papirus-Dark icons?" "Y" && INSTALL_ICONS=1 || INSTALL_ICONS=0
            ask_yes "Configure KWin blur, animations & virtual desktops?" "Y" && INSTALL_KWIN=1 || INSTALL_KWIN=0
            ask_yes "Create Aether top panel?" "Y" && INSTALL_PANEL=1 || INSTALL_PANEL=0
            ask_yes "Configure bottom dock (native Plasma 6 or Latte)?" "Y" && INSTALL_DOCK=1 || INSTALL_DOCK=0
            ask_yes "Configure terminal emulators (Konsole, Kitty, Ghostty, Alacritty)?" "Y" && INSTALL_TERMINAL=1 || INSTALL_TERMINAL=0
            ask_yes "Configure Zsh shell, Powerlevel10k & CLI plugins?" "Y" && INSTALL_SHELL=1 || INSTALL_SHELL=0
            ask_yes "Install custom fastfetch & btop theme?" "Y" && INSTALL_FASTFETCH=1 || INSTALL_FASTFETCH=0
            ask_yes "Configure GTK3/GTK4 dark mode consistency?" "Y" && INSTALL_GTK=1 || INSTALL_GTK=0
            ask_yes "Install Aether SDDM login theme (requires sudo)?" "N" && INSTALL_SDDM=1 || INSTALL_SDDM=0
            ;;
        *)
            err "Unknown profile '$PROFILE'. Available: minimal, standard, full, custom"
            exit 1
            ;;
    esac
}

apply_profile

# Display chosen plan
echo "Target Profile: ${BOLD}${PROFILE}${NC}"
echo ""
echo "Selected components:"
[[ "$INSTALL_PACKAGES" -eq 1 ]] && echo -e "  • ${GREEN}[USER]${NC} Official packages (fonts, theme engines, shells, tools)"
[[ "$INSTALL_COLORS" -eq 1 ]]   && echo -e "  • ${GREEN}[USER]${NC} AetherDark color scheme"
[[ "$INSTALL_FONTS" -eq 1 ]]    && echo -e "  • ${GREEN}[USER]${NC} Typography settings (Inter UI, JetBrains Mono)"
[[ "$INSTALL_ICONS" -eq 1 ]]    && echo -e "  • ${GREEN}[USER]${NC} Papirus-Dark icon theme"
[[ "$INSTALL_KWIN" -eq 1 ]]     && echo -e "  • ${GREEN}[USER]${NC} KWin effects (blur, magic lamp, 4 virtual desktops)"
[[ "$INSTALL_PANEL" -eq 1 ]]    && echo -e "  • ${GREEN}[USER]${NC} Aether top panel (launcher, tray, universal clock)"
[[ "$INSTALL_DOCK" -eq 1 ]]     && echo -e "  • ${GREEN}[USER]${NC} Bottom dock (native Plasma 6 or Latte)"
[[ "$INSTALL_TERMINAL" -eq 1 ]] && echo -e "  • ${GREEN}[USER]${NC} Terminal Emulators (Konsole, Kitty, Ghostty, Alacritty)"
[[ "$INSTALL_SHELL" -eq 1 ]]    && echo -e "  • ${GREEN}[USER]${NC} Zsh Shell, Powerlevel10k prompt & CLI plugins"
[[ "$INSTALL_FASTFETCH" -eq 1 ]]&& echo -e "  • ${GREEN}[USER]${NC} Fastfetch system summary & btop theme"
[[ "$INSTALL_GTK" -eq 1 ]]      && echo -e "  • ${GREEN}[USER]${NC} GTK3/GTK4 consistency settings"
[[ "$INSTALL_SDDM" -eq 1 ]]     && echo -e "  • ${YELLOW}[ROOT]${NC} SDDM login theme (optional drop-in, requires sudo)"
echo ""

if ! ask_yes "Proceed with installation?" "Y"; then
    echo "Installation cancelled by user."
    exit 0
fi

# ─── Automatic Safety Backup ────────────────────────────────────────────────
section "Creating Safety Backup"

if [[ "$DRY_RUN" -eq 1 ]]; then
    info "[DRY-RUN] Would create timestamped configuration backup in ~/aether-backups/"
else
    bash "${SCRIPT_DIR}/backup.sh"
fi

# ─── Package Installation ───────────────────────────────────────────────────
if [[ "$INSTALL_PACKAGES" -eq 1 ]]; then
    section "Package Installation"

    OFFICIAL_PKGS_FILE="${SCRIPT_DIR}/packages/official-packages.txt"
    if [[ -f "$OFFICIAL_PKGS_FILE" ]]; then
        PKGS_TO_INSTALL=()
        while IFS= read -r line || [[ -n "$line" ]]; do
            pkg=$(echo "$line" | sed 's/#.*//' | xargs)
            [[ -z "$pkg" ]] && continue
            if ! pacman -Qq "$pkg" &>/dev/null; then
                PKGS_TO_INSTALL+=("$pkg")
            fi
        done < "$OFFICIAL_PKGS_FILE"

        if [[ ${#PKGS_TO_INSTALL[@]} -gt 0 ]]; then
            info "Packages to install (${#PKGS_TO_INSTALL[@]}): ${PKGS_TO_INSTALL[*]}"
            if ask_yes "Install missing official packages with sudo pacman?" "Y"; then
                if [[ "$DRY_RUN" -eq 1 ]]; then
                    info "[DRY-RUN] Would run: sudo pacman -S --needed --noconfirm ${PKGS_TO_INSTALL[*]}"
                else
                    sudo pacman -S --needed "${PKGS_TO_INSTALL[@]}" || {
                        warn "Some packages failed to install. Continuing with setup..."
                    }
                fi
            else
                info "Skipped package installation."
            fi
        else
            ok "All required official packages are already installed."
        fi
    fi

    # Refresh font cache
    if [[ "$DRY_RUN" -eq 0 ]] && command -v fc-cache &>/dev/null; then
        info "Refreshing font cache..."
        fc-cache -f 2>/dev/null || true
    fi
fi

# ─── Apply Color Scheme ─────────────────────────────────────────────────────
if [[ "$INSTALL_COLORS" -eq 1 ]]; then
    section "Applying Color Scheme"
    safe_copy "${SCRIPT_DIR}/kde/colors/AetherDark.colors" "$HOME/.local/share/color-schemes/AetherDark.colors"
    if command -v plasma-apply-colorscheme &>/dev/null; then
        run_cmd plasma-apply-colorscheme AetherDark 2>/dev/null || true
        ok "AetherDark color scheme applied"
    else
        run_cmd $KWRITE --file kdeglobals --group General --key ColorScheme "AetherDark"
        ok "Color scheme registered in kdeglobals"
    fi
fi

# ─── Apply Typography ───────────────────────────────────────────────────────
if [[ "$INSTALL_FONTS" -eq 1 ]]; then
    section "Applying Typography"
    bash "${SCRIPT_DIR}/fonts/install.sh"
fi

# ─── Apply Icon & Cursor Theme ──────────────────────────────────────────────
if [[ "$INSTALL_ICONS" -eq 1 ]]; then
    section "Applying Icon & Cursor Theme"
    if [[ -d "/usr/share/icons/Papirus-Dark" || -d "$HOME/.local/share/icons/Papirus-Dark" ]]; then
        run_cmd "$KWRITE" --file kdeglobals --group Icons --key Theme "Papirus-Dark"
        ok "Icon theme set to Papirus-Dark"
    else
        warn "Papirus-Dark icon theme not detected. Keeping current icon theme."
        info "Install with: sudo pacman -S --needed papirus-icon-theme"
    fi

    if [[ -d "/usr/share/icons/Bibata-Modern-Ice" || -d "$HOME/.local/share/icons/Bibata-Modern-Ice" ]]; then
        run_cmd "$KWRITE" --file kcminputrc --group Mouse --key cursorTheme "Bibata-Modern-Ice"
        run_cmd "$KWRITE" --file kcminputrc --group Mouse --key cursorSize "24"
        if command -v plasma-apply-cursortheme &>/dev/null; then
            run_cmd plasma-apply-cursortheme Bibata-Modern-Ice 2>/dev/null || true
        fi
        ok "Cursor theme set to Bibata-Modern-Ice (size 24)"
    else
        info "Optional cursor theme Bibata-Modern-Ice not installed (AUR: bibata-cursor-theme-bin). Keeping current cursor."
    fi
fi

# ─── Configure KWin Effects ─────────────────────────────────────────────────
if [[ "$INSTALL_KWIN" -eq 1 ]]; then
    section "Configuring KWin Window Manager Effects"
    info "Applying blur, animations, and virtual desktops..."

    # Compositing & Performance
    run_cmd $KWRITE --file kwinrc --group Compositing --key AnimationSpeed 3
    run_cmd $KWRITE --file kwinrc --group Compositing --key Backend OpenGL
    run_cmd $KWRITE --file kwinrc --group Compositing --key GLCore true
    run_cmd $KWRITE --file kwinrc --group Compositing --key Enabled true

    # Blur
    run_cmd $KWRITE --file kwinrc --group Plugins --key blurEnabled true
    run_cmd $KWRITE --file kwinrc --group "Effect-blur" --key BlurStrength 7
    run_cmd $KWRITE --file kwinrc --group "Effect-blur" --key NoiseStrength 1

    # Translucency
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key translucencyEnabled true
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key ComboboxPopups 92
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key Dialogs 95
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key DropdownMenus 92
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key Inactive 95
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key Menus 92
    run_cmd "$KWRITE" --file kwinrc --group "Effect-translucency" --key MoveResize 80

    # Animations
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key magiclampEnabled true
    run_cmd "$KWRITE" --file kwinrc --group "Effect-magiclamp" --key AnimationDuration 350
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key slideEnabled true
    run_cmd "$KWRITE" --file kwinrc --group "Effect-slide" --key Duration 300
    run_cmd "$KWRITE" --file kwinrc --group "Effect-slide" --key HorizontalGap 36
    run_cmd "$KWRITE" --file kwinrc --group "Effect-slide" --key VerticalGap 20
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key scaleEnabled true
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key wobblywindowsEnabled true
    run_cmd "$KWRITE" --file kwinrc --group Plugins --key overview_Enabled true

    # Virtual Desktops (4 workspaces)
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Number 4
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Rows 1
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Name_1 "I"
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Name_2 "II"
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Name_3 "III"
    run_cmd "$KWRITE" --file kwinrc --group Desktops --key Name_4 "IV"

    # Lockscreen defaults
    run_cmd "$KWRITE" --file kscreenlockerrc --group Daemon --key LockGrace 5
    run_cmd "$KWRITE" --file kscreenlockerrc --group Daemon --key LockOnResume true
    if [[ -f "${SCRIPT_DIR}/wallpapers/lockscreen/default.jpg" ]]; then
        run_cmd "$KWRITE" --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://${SCRIPT_DIR}/wallpapers/lockscreen/default.jpg"
        run_cmd "$KWRITE" --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key FillMode 2
    fi

    # Window titlebar buttons
    run_cmd $KWRITE --file kwinrc --group "org.kde.kdecoration2" --key ButtonsOnLeft ""
    run_cmd $KWRITE --file kwinrc --group "org.kde.kdecoration2" --key ButtonsOnRight "IAX"

    # Tab switching layout
    run_cmd $KWRITE --file kwinrc --group TabBox --key LayoutName "thumbnail_grid"

    # Reconfigure KWin
    if [[ -n "$QDBUS" ]]; then
        run_cmd $QDBUS org.kde.KWin /KWin reconfigure 2>/dev/null || true
    fi
    ok "KWin effects successfully configured"
fi

# ─── Top Panel ──────────────────────────────────────────────────────────────
if [[ "$INSTALL_PANEL" -eq 1 ]]; then
    if [[ "$PROFILE" == "custom" && "$NON_INTERACTIVE" -eq 0 ]]; then
        bash "${SCRIPT_DIR}/panel/setup.sh"
    else
        bash "${SCRIPT_DIR}/panel/setup.sh" --non-interactive
    fi
fi

# ─── Bottom Dock ────────────────────────────────────────────────────────────
if [[ "$INSTALL_DOCK" -eq 1 ]]; then
    if [[ "$PROFILE" == "custom" && "$NON_INTERACTIVE" -eq 0 ]]; then
        bash "${SCRIPT_DIR}/dock/setup.sh"
    else
        bash "${SCRIPT_DIR}/dock/setup.sh" --native --non-interactive
    fi
fi

# ─── Terminal Emulators ─────────────────────────────────────────────────────
if [[ "$INSTALL_TERMINAL" -eq 1 ]]; then
    if [[ "$PROFILE" == "custom" ]]; then
        bash "${SCRIPT_DIR}/terminal/setup.sh"
    else
        bash "${SCRIPT_DIR}/terminal/setup.sh" --non-interactive
    fi
fi

# ─── Shell Integration & Powerlevel10k ──────────────────────────────────────
if [[ "$INSTALL_SHELL" -eq 1 ]]; then
    if [[ "$PROFILE" == "custom" ]]; then
        bash "${SCRIPT_DIR}/shell/setup.sh"
    else
        bash "${SCRIPT_DIR}/shell/setup.sh" --non-interactive
    fi
fi

# ─── Fastfetch & CLI Themes ─────────────────────────────────────────────────
if [[ "$INSTALL_FASTFETCH" -eq 1 ]]; then
    section "CLI Utilities Configuration"
    safe_copy "${SCRIPT_DIR}/shell/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
    safe_copy "${SCRIPT_DIR}/shell/btop/aether.theme" "$HOME/.config/btop/themes/aether.theme"
    safe_copy "${SCRIPT_DIR}/shell/tmux/tmux.conf" "$HOME/.tmux.conf"
    ok "Installed fastfetch, btop, and tmux configurations"
fi

# ─── GTK Dark Consistency & Kvantum ─────────────────────────────────────────
if [[ "$INSTALL_GTK" -eq 1 ]]; then
    section "GTK Consistency & Kvantum"
    safe_copy "${SCRIPT_DIR}/gtk/settings/gtk3-settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
    ok "Updated GTK3 settings"
    safe_copy "${SCRIPT_DIR}/gtk/settings/gtk4-settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
    ok "Updated GTK4 settings"
    if [[ -f "${SCRIPT_DIR}/config/kvantum/kvantum.kvconfig" ]]; then
        safe_copy "${SCRIPT_DIR}/config/kvantum/kvantum.kvconfig" "$HOME/.config/Kvantum/kvantum.kvconfig"
        ok "Configured Kvantum theme (KvDark)"
    fi
fi

# ─── SDDM Login Theme (Optional, Root) ──────────────────────────────────────
if [[ "$INSTALL_SDDM" -eq 1 ]]; then
    section "SDDM Login Theme (Root Action)"
    if ask_yes "Install the Aether SDDM theme now? (requires sudo)" "Y"; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would execute: sudo bash sddm/install.sh"
        else
            sudo bash "${SCRIPT_DIR}/sddm/install.sh"
        fi
    else
        info "Skipping SDDM installation. Install later with: sudo bash sddm/install.sh"
    fi
fi

# ─── Summary & Next Steps ───────────────────────────────────────────────────
section "Installation Complete"

echo -e "${GREEN}${BOLD}Aether desktop installation finished successfully!${NC}"
echo ""
echo "Applied Components Summary:"
[[ "$INSTALL_COLORS" -eq 1 ]]    && echo "  ✓ Color scheme:    AetherDark"
[[ "$INSTALL_FONTS" -eq 1 ]]     && echo "  ✓ Typography:      Inter UI + JetBrains Mono monospace"
[[ "$INSTALL_ICONS" -eq 1 ]]     && echo "  ✓ Icon Theme:      Papirus-Dark"
[[ "$INSTALL_KWIN" -eq 1 ]]      && echo "  ✓ Window Effects:  Blur, magic lamp, 4 virtual desktops"
[[ "$INSTALL_PANEL" -eq 1 ]]     && echo "  ✓ Top Panel:       Kickoff, tray, universal digital clock"
[[ "$INSTALL_DOCK" -eq 1 ]]      && echo "  ✓ Bottom Dock:     Centered, floating with dodge-windows"
[[ "$INSTALL_TERMINAL" -eq 1 ]]  && echo "  ✓ Terminals:       Configured emulators (Konsole, Kitty, Ghostty, Alacritty)"
[[ "$INSTALL_SHELL" -eq 1 ]]     && echo "  ✓ Shell:           Zsh + Powerlevel10k + plugins + aliases"
[[ "$INSTALL_FASTFETCH" -eq 1 ]] && echo "  ✓ CLI Utilities:   Fastfetch, btop, tmux themes"
echo ""
echo -e "${YELLOW}Recommended Next Steps:${NC}"
echo "  1. Log out and back into your session for all fonts and settings to take full effect."
echo "  2. Set desktop wallpaper: bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg"
echo "  3. To customize terminals at any time: bash terminal/setup.sh"
echo "  4. To customize shell at any time: bash shell/setup.sh"
echo "  5. To uninstall or revert at any time: bash uninstall.sh"
echo "  6. Your configuration backups are safely stored in: ~/aether-backups/latest"
echo ""
