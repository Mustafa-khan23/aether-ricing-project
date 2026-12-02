#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Terminal Setup & Switcher
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Modular configuration script for supported terminal emulators:
#   1. Konsole
#   2. Kitty
#   3. Ghostty
#   4. Alacritty
#
# Usage:
#   bash terminal/setup.sh [OPTIONS]
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Source shared library
# shellcheck source=../scripts/lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
else
    echo "[ERR ] scripts/lib/common.sh not found." >&2
    exit 1
fi

# ─── Options & Flags ────────────────────────────────────────────────────────
SETUP_KONSOLE=0
SETUP_KITTY=0
SETUP_GHOSTTY=0
SETUP_ALACRITTY=0
SET_DEFAULT=""
OPACITY_MODE="translucent" # solid (1.0), translucent (0.90), glass (0.85)
NON_INTERACTIVE="${NON_INTERACTIVE:-0}"
DRY_RUN="${DRY_RUN:-0}"

print_usage() {
    cat << EOF
Aether Terminal Setup — Configure and theme terminal emulators

Usage:
  bash terminal/setup.sh [OPTIONS]

Options:
  -a, --all                 Configure all detected/supported terminal emulators
  -k, --konsole             Configure Konsole (KDE Terminal)
  -t, --kitty               Configure Kitty
  -g, --ghostty             Configure Ghostty
  -c, --alacritty           Configure Alacritty
  -o, --opacity <mode>      Opacity style: solid (1.0), translucent (0.90, default), glass (0.85)
  -d, --default <emulator>  Set system/KDE default terminal (konsole, kitty, ghostty, alacritty)
  -n, --dry-run             Preview actions without writing changes to disk
  -y, --non-interactive     Accept all prompts with default settings
  -h, --help                Show this help message and exit

Examples:
  bash terminal/setup.sh --all
  bash terminal/setup.sh --kitty --opacity glass --default kitty
  bash terminal/setup.sh --dry-run
EOF
}

# Parse CLI arguments
INTERACTIVE=1
while [[ $# -gt 0 ]]; do
    case "$1" in
        -a|--all)
            SETUP_KONSOLE=1
            SETUP_KITTY=1
            SETUP_GHOSTTY=1
            SETUP_ALACRITTY=1
            INTERACTIVE=0
            shift
            ;;
        -k|--konsole)
            SETUP_KONSOLE=1
            INTERACTIVE=0
            shift
            ;;
        -t|--kitty)
            SETUP_KITTY=1
            INTERACTIVE=0
            shift
            ;;
        -g|--ghostty)
            SETUP_GHOSTTY=1
            INTERACTIVE=0
            shift
            ;;
        -c|--alacritty)
            SETUP_ALACRITTY=1
            INTERACTIVE=0
            shift
            ;;
        -o|--opacity)
            if [[ $# -lt 2 ]]; then
                err "Option $1 requires an argument (solid, translucent, glass)."
                exit 1
            fi
            OPACITY_MODE="$2"
            shift 2
            ;;
        -d|--default)
            if [[ $# -lt 2 ]]; then
                err "Option $1 requires an argument (konsole, kitty, ghostty, alacritty)."
                exit 1
            fi
            SET_DEFAULT="$2"
            shift 2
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

case "$OPACITY_MODE" in
    solid|translucent|glass) ;;
    *)
        err "Invalid opacity mode: '$OPACITY_MODE'. Expected: solid, translucent, or glass."
        exit 1
        ;;
esac

if [[ -n "$SET_DEFAULT" ]]; then
    case "$SET_DEFAULT" in
        konsole|kitty|ghostty|alacritty) ;;
        *)
            err "Invalid default terminal: '$SET_DEFAULT'. Expected: konsole, kitty, ghostty, or alacritty."
            exit 1
            ;;
    esac
fi

# ─── Interactive Terminal Selection ─────────────────────────────────────────
if [[ "$INTERACTIVE" -eq 1 && "$NON_INTERACTIVE" -eq 0 ]]; then
    section "Terminal Emulator Configuration Wizard"

    echo "Detected installed terminal emulators:"
    INSTALLED_TERMS=($(detect_installed_terminals))
    if [[ ${#INSTALLED_TERMS[@]} -gt 0 ]]; then
        for t in "${INSTALLED_TERMS[@]}"; do
            echo -e "  • ${GREEN}[INSTALLED]${NC} $t"
        done
    else
        echo -e "  • ${YELLOW}[NONE DETECTED]${NC} (Configs can still be placed for future use)"
    fi
    echo ""

    ask_yes "Configure Konsole (KDE native)?" "Y" && SETUP_KONSOLE=1 || SETUP_KONSOLE=0
    ask_yes "Configure Kitty?" "$([[ " ${INSTALLED_TERMS[*]:-} " =~ " kitty " ]] && echo "Y" || echo "N")" && SETUP_KITTY=1 || SETUP_KITTY=0
    ask_yes "Configure Ghostty?" "$([[ " ${INSTALLED_TERMS[*]:-} " =~ " ghostty " ]] && echo "Y" || echo "N")" && SETUP_GHOSTTY=1 || SETUP_GHOSTTY=0
    ask_yes "Configure Alacritty?" "$([[ " ${INSTALLED_TERMS[*]:-} " =~ " alacritty " ]] && echo "Y" || echo "N")" && SETUP_ALACRITTY=1 || SETUP_ALACRITTY=0

    echo ""
    echo "Select opacity & background style:"
    echo "  [1] Translucent (0.90 opacity, recommended) — Balanced contrast & glass effect"
    echo "  [2] Solid (1.0 opacity) — Maximum text clarity and sunlight contrast"
    echo "  [3] Glassmorphic (0.85 opacity + blur) — Deep-space glassmorphism"
    read -rp "$(echo -e "${YELLOW}[?]${NC} Select opacity [1-3] (default: 1): ")" OP_CHOICE
    case "${OP_CHOICE:-1}" in
        2) OPACITY_MODE="solid" ;;
        3) OPACITY_MODE="glass" ;;
        *) OPACITY_MODE="translucent" ;;
    esac
elif [[ "$INTERACTIVE" -eq 1 && "$NON_INTERACTIVE" -eq 1 ]]; then
    # In non-interactive mode with no explicit flags, configure all installed or default to Konsole
    SETUP_KONSOLE=1
    command -v kitty &>/dev/null && SETUP_KITTY=1 || true
    command -v ghostty &>/dev/null && SETUP_GHOSTTY=1 || true
    command -v alacritty &>/dev/null && SETUP_ALACRITTY=1 || true
fi

# Ensure at least one terminal is configured
if [[ "$SETUP_KONSOLE" -eq 0 && "$SETUP_KITTY" -eq 0 && "$SETUP_GHOSTTY" -eq 0 && "$SETUP_ALACRITTY" -eq 0 ]]; then
    warn "No terminal emulator was selected. Defaulting to Konsole."
    SETUP_KONSOLE=1
fi

# ─── Configuration Handlers ─────────────────────────────────────────────────

configure_konsole() {
    section "Configuring Konsole"
    local konsole_dir="$HOME/.local/share/konsole"
    local kwrite
    kwrite="$(get_kwriteconfig)"

    safe_copy "${SCRIPT_DIR}/konsole/AetherDark.colorscheme" "${konsole_dir}/AetherDark.colorscheme"
    safe_copy "${SCRIPT_DIR}/konsole/AetherDarkBlur.colorscheme" "${konsole_dir}/AetherDarkBlur.colorscheme"
    safe_copy "${SCRIPT_DIR}/konsole/Aether.profile" "${konsole_dir}/Aether.profile"

    # Set appropriate color scheme based on opacity selection
    if [[ -n "$kwrite" ]]; then
        if [[ "$OPACITY_MODE" == "solid" ]]; then
            run_cmd "$kwrite" --file "${konsole_dir}/Aether.profile" --group Appearance --key ColorScheme "AetherDark"
        else
            run_cmd "$kwrite" --file "${konsole_dir}/Aether.profile" --group Appearance --key ColorScheme "AetherDarkBlur"
        fi
        run_cmd "$kwrite" --file konsolerc --group "Desktop Entry" --key DefaultProfile "Aether.profile"
    fi

    ok "Konsole Aether profile & color schemes installed as default"
}

configure_kitty() {
    section "Configuring Kitty"
    local kitty_dest="$HOME/.config/kitty"

    safe_copy "${SCRIPT_DIR}/kitty/aether-theme.conf" "${kitty_dest}/aether-theme.conf"
    safe_copy "${SCRIPT_DIR}/kitty/kitty.conf" "${kitty_dest}/kitty.conf"

    # Adjust opacity if needed
    if [[ "$OPACITY_MODE" == "solid" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^background_opacity.*/background_opacity 1.0/' "${kitty_dest}/kitty.conf"
        sed -i 's/^background_blur.*/background_blur 0/' "${kitty_dest}/kitty.conf"
    elif [[ "$OPACITY_MODE" == "glass" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^background_opacity.*/background_opacity 0.85/' "${kitty_dest}/kitty.conf"
        sed -i 's/^background_blur.*/background_blur 1/' "${kitty_dest}/kitty.conf"
    fi

    ok "Kitty configuration & Aether theme installed to ~/.config/kitty/"
}

configure_ghostty() {
    section "Configuring Ghostty"
    local ghostty_dest="$HOME/.config/ghostty"
    local themes_dest="${ghostty_dest}/themes"

    safe_copy "${SCRIPT_DIR}/ghostty/themes/aether" "${themes_dest}/aether"
    safe_copy "${SCRIPT_DIR}/ghostty/config" "${ghostty_dest}/config"

    # Adjust opacity if needed
    if [[ "$OPACITY_MODE" == "solid" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^background-opacity.*/background-opacity = 1.0/' "${ghostty_dest}/config"
        sed -i 's/^background-blur.*/background-blur = false/' "${ghostty_dest}/config"
    elif [[ "$OPACITY_MODE" == "glass" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^background-opacity.*/background-opacity = 0.85/' "${ghostty_dest}/config"
        sed -i 's/^background-blur.*/background-blur = true/' "${ghostty_dest}/config"
    fi

    ok "Ghostty configuration & Aether theme installed to ~/.config/ghostty/"
}

configure_alacritty() {
    section "Configuring Alacritty"
    local alacritty_dest="$HOME/.config/alacritty"

    safe_copy "${SCRIPT_DIR}/alacritty/aether.toml" "${alacritty_dest}/aether.toml"
    safe_copy "${SCRIPT_DIR}/alacritty/alacritty.toml" "${alacritty_dest}/alacritty.toml"

    # Adjust opacity if needed
    if [[ "$OPACITY_MODE" == "solid" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^opacity = .*/opacity = 1.0/' "${alacritty_dest}/alacritty.toml"
        sed -i 's/^blur = .*/blur = false/' "${alacritty_dest}/alacritty.toml"
    elif [[ "$OPACITY_MODE" == "glass" && "$DRY_RUN" -eq 0 ]]; then
        sed -i 's/^opacity = .*/opacity = 0.85/' "${alacritty_dest}/alacritty.toml"
        sed -i 's/^blur = .*/blur = true/' "${alacritty_dest}/alacritty.toml"
    fi

    ok "Alacritty configuration & Aether theme installed to ~/.config/alacritty/"
}

# Execute selected configurations
[[ "$SETUP_KONSOLE" -eq 1 ]]   && configure_konsole
[[ "$SETUP_KITTY" -eq 1 ]]     && configure_kitty
[[ "$SETUP_GHOSTTY" -eq 1 ]]   && configure_ghostty
[[ "$SETUP_ALACRITTY" -eq 1 ]] && configure_alacritty

# ─── Default Terminal Selection ─────────────────────────────────────────────
if [[ -n "$SET_DEFAULT" ]]; then
    set_kde_default_terminal "$SET_DEFAULT"
elif [[ "$INTERACTIVE" -eq 1 && "$NON_INTERACTIVE" -eq 0 ]]; then
    echo ""
    if ask_yes "Would you like to set one as your default KDE terminal?" "Y"; then
        echo "Choose default terminal emulator:"
        echo "  [1] Konsole"
        echo "  [2] Kitty"
        echo "  [3] Ghostty"
        echo "  [4] Alacritty"
        read -rp "$(echo -e "${YELLOW}[?]${NC} Select default [1-4] (default: 1): ")" DEF_CHOICE
        case "${DEF_CHOICE:-1}" in
            2) set_kde_default_terminal "kitty" ;;
            3) set_kde_default_terminal "ghostty" ;;
            4) set_kde_default_terminal "alacritty" ;;
            *) set_kde_default_terminal "konsole" ;;
        esac
    fi
fi

ok "Terminal configuration complete!"
