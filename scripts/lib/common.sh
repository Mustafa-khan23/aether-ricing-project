#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Shared Function Library
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Common functions for logging, system detection, path resolution,
# backups, and safety checks used across all Aether scripts.
# =============================================================================

# Prevent double inclusion
[[ -n "${_AETHER_COMMON_SH:-}" ]] && return 0
readonly _AETHER_COMMON_SH=1

# Strict mode
set -Eeuo pipefail

# ─── Terminal Colors & Formatting ───────────────────────────────────────────
if [[ -t 1 ]] && command -v tput &>/dev/null && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    BLUE='\033[0;34m'
    CYAN='\033[0;36m'
    YELLOW='\033[1;33m'
    MAGENTA='\033[0;35m'
    BOLD='\033[1m'
    DIM='\033[2m'
    NC='\033[0m'
else
    RED=''
    GREEN=''
    BLUE=''
    CYAN=''
    YELLOW=''
    MAGENTA=''
    BOLD=''
    DIM=''
    NC=''
fi

# ─── Logging Helpers ────────────────────────────────────────────────────────
info()    { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()      { echo -e "${GREEN}[ OK ]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
err()     { echo -e "${RED}[ERR ]${NC} $*" >&2; }
section() { echo -e "\n${CYAN}${BOLD}═══ $* ═══${NC}\n"; }

# ─── User Prompts ───────────────────────────────────────────────────────────
ask_yes() {
    local prompt="$1"
    local default="${2:-N}"
    local prompt_suffix="(y/N)"
    [[ "$default" =~ ^[Yy]$ ]] && prompt_suffix="(Y/n)"

    # If running non-interactively or in auto-confirm mode
    if [[ "${NON_INTERACTIVE:-0}" -eq 1 ]]; then
        [[ "$default" =~ ^[Yy]$ ]] && return 0 || return 1
    fi

    local reply
    read -rp "$(echo -e "${YELLOW}[?]${NC} ${prompt} ${prompt_suffix}: ")" reply || return 1
    reply="${reply:-$default}"
    [[ "$reply" =~ ^[Yy]$ ]]
}

# ─── Safe Execution & Dry-Run ───────────────────────────────────────────────
DRY_RUN="${DRY_RUN:-0}"

run_cmd() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo -e "${DIM}[DRY-RUN] $*${NC}"
        return 0
    fi
    "$@"
}

safe_copy() {
    local src="$1"
    local dest="$2"

    if [[ ! -e "$src" ]]; then
        warn "Source file does not exist: $src"
        return 1
    fi

    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo -e "${DIM}[DRY-RUN] cp -a \"$src\" \"$dest\"${NC}"
        return 0
    fi

    local dest_dir
    if [[ -d "$dest" ]]; then
        dest_dir="$dest"
    else
        dest_dir="$(dirname "$dest")"
    fi
    mkdir -p "$dest_dir"
    cp -a "$src" "$dest"
}

# ─── System & Environment Detection ────────────────────────────────────────
check_arch_linux() {
    if [[ -f /etc/arch-release ]] || [[ -f /etc/artix-release ]] || \
       ( [[ -f /etc/os-release ]] && grep -qE '^ID(_LIKE)?=.*(arch|endeavouros|manjaro|artix)' /etc/os-release ); then
        return 0
    fi
    return 1
}

detect_plasma_version() {
    if command -v plasmashell &>/dev/null; then
        plasmashell --version 2>/dev/null | grep -oP '[\d.]+' || echo "unknown"
    else
        echo "none"
    fi
}

detect_session_type() {
    echo "${XDG_SESSION_TYPE:-unknown}"
}

detect_aur_helper() {
    if command -v paru &>/dev/null; then
        echo "paru"
    elif command -v yay &>/dev/null; then
        echo "yay"
    else
        echo ""
    fi
}

get_kwriteconfig() {
    if command -v kwriteconfig6 &>/dev/null; then
        echo "kwriteconfig6"
    elif command -v kwriteconfig5 &>/dev/null; then
        echo "kwriteconfig5"
    else
        echo ""
    fi
}

get_qdbus() {
    if command -v qdbus6 &>/dev/null; then
        echo "qdbus6"
    elif command -v qdbus &>/dev/null; then
        echo "qdbus"
    else
        echo ""
    fi
}

# ─── Terminal Detection & Management ───────────────────────────────────────
detect_installed_terminals() {
    local installed=()
    command -v konsole &>/dev/null && installed+=("konsole")
    command -v kitty &>/dev/null && installed+=("kitty")
    command -v ghostty &>/dev/null && installed+=("ghostty")
    command -v alacritty &>/dev/null && installed+=("alacritty")
    echo "${installed[@]:-}"
}

get_terminal_desktop_file() {
    local term="$1"
    case "$term" in
        konsole)
            echo "org.kde.konsole.desktop"
            ;;
        kitty)
            echo "kitty.desktop"
            ;;
        ghostty)
            if [[ -f "/usr/share/applications/com.mitchellh.ghostty.desktop" ]]; then
                echo "com.mitchellh.ghostty.desktop"
            else
                echo "ghostty.desktop"
            fi
            ;;
        alacritty)
            if [[ -f "/usr/share/applications/Alacritty.desktop" ]]; then
                echo "Alacritty.desktop"
            else
                echo "alacritty.desktop"
            fi
            ;;
        *)
            echo "${term}.desktop"
            ;;
    esac
}

set_kde_default_terminal() {
    local term="$1"
    local kwrite
    kwrite="$(get_kwriteconfig)"
    [[ -z "$kwrite" ]] && return 1

    local desktop_entry
    desktop_entry="$(get_terminal_desktop_file "$term")"

    run_cmd "$kwrite" --file kdeglobals --group General --key TerminalApplication "$term"
    run_cmd "$kwrite" --file kdeglobals --group General --key TerminalService "$desktop_entry"
    ok "Set default KDE terminal to: ${term} (${desktop_entry})"
}

# ─── Backup Helpers ─────────────────────────────────────────────────────────
BACKUP_BASE_DIR="${HOME}/aether-backups"

create_backup_session() {
    local timestamp
    timestamp="$(date +%Y%m%d_%H%M%S)"
    local session_dir="${BACKUP_BASE_DIR}/${timestamp}"

    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "$session_dir"
        return 0
    fi

    mkdir -p "$session_dir"
    cat > "${session_dir}/manifest.txt" << EOF
Aether Configuration Backup
Timestamp: $(date -R)
Plasma Version: $(detect_plasma_version)
Session: $(detect_session_type)
User: ${USER:-unknown}
EOF
    echo "$session_dir"
}

backup_file() {
    local file="$1"
    local session_dir="$2"
    local subcategory="${3:-misc}"

    if [[ -f "$file" ]]; then
        local target_dir="${session_dir}/${subcategory}"
        if [[ "$DRY_RUN" -eq 1 ]]; then
            echo -e "${DIM}[DRY-RUN] Backup $file -> ${target_dir}/$(basename "$file")${NC}"
            return 0
        fi
        mkdir -p "$target_dir"
        cp -a "$file" "${target_dir}/$(basename "$file")"
        echo "${subcategory}/$(basename "$file") <- ${file}" >> "${session_dir}/manifest.txt"
    fi
}

backup_dir() {
    local dir="$1"
    local session_dir="$2"
    local subcategory="${3:-misc}"

    if [[ -d "$dir" ]]; then
        local target_dir="${session_dir}/${subcategory}"
        if [[ "$DRY_RUN" -eq 1 ]]; then
            echo -e "${DIM}[DRY-RUN] Backup directory $dir -> ${target_dir}/$(basename "$dir")${NC}"
            return 0
        fi
        mkdir -p "$target_dir"
        cp -a "$dir" "${target_dir}/"
        echo "${subcategory}/$(basename "$dir")/ <- ${dir}" >> "${session_dir}/manifest.txt"
    fi
}

finalize_backup_session() {
    local session_dir="$1"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        return 0
    fi
    ln -sfn "$session_dir" "${BACKUP_BASE_DIR}/latest"
}
