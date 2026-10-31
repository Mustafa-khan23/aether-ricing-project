#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Shell & Prompt Setup Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Modular configuration script for Zsh, Powerlevel10k, plugins, and aliases.
# Non-destructive: uses bounded block injection to preserve existing dotfiles.
#
# Usage:
#   bash shell/setup.sh [OPTIONS]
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
SETUP_ZSH=1
SETUP_P10K=1
PROMPT_CHSH=0
NON_INTERACTIVE="${NON_INTERACTIVE:-0}"
DRY_RUN="${DRY_RUN:-0}"

print_usage() {
    cat << EOF
Aether Shell Setup — Configure Zsh, Powerlevel10k, and CLI ergonomics

Usage:
  bash shell/setup.sh [OPTIONS]

Options:
  --no-p10k             Skip Powerlevel10k theme configuration
  --chsh                Prompt to change default login shell to Zsh
  -n, --dry-run         Preview all actions without writing to disk
  -y, --non-interactive Accept defaults without interactive prompts
  -h, --help            Show this help message and exit

Examples:
  bash shell/setup.sh
  bash shell/setup.sh --chsh
  bash shell/setup.sh --dry-run
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-p10k)
            SETUP_P10K=0
            shift
            ;;
        --chsh)
            PROMPT_CHSH=1
            shift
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

section "Aether — Shell Configuration"

# 1. Verify Zsh is available
if ! command -v zsh &>/dev/null; then
    warn "Zsh is not currently installed on this system."
    info "You can install it with: sudo pacman -S --needed zsh"
    if ! ask_yes "Proceed with creating Zsh configuration files anyway?" "Y"; then
        echo "Cancelled."
        exit 0
    fi
else
    ok "Zsh detected: $(zsh --version)"
fi

# 2. Setup Powerlevel10k configuration
if [[ "$SETUP_P10K" -eq 1 ]]; then
    info "Deploying Aether Powerlevel10k configuration..."
    safe_copy "${SCRIPT_DIR}/zsh/.p10k.zsh" "$HOME/.p10k.zsh"
    ok "Installed ~/.p10k.zsh"
fi

# 3. Setup ~/.zshrc (Template or Bounded Injection)
TARGET_ZSHRC="$HOME/.zshrc"
BLOCK_START="# >>> Aether Shell Additions >>>"
BLOCK_END="# <<< Aether Shell Additions <<<"

AETHER_BLOCK=$(cat << EOF
${BLOCK_START}
# DO NOT EDIT THIS BLOCK DIRECTLY - Managed by Aether Ricing Project
AETHER_ROOT_DIR="${AETHER_ROOT_DIR:-${PROJECT_DIR}}"
[[ -f "\${AETHER_ROOT_DIR}/shell/zsh/plugins.zsh" ]] && source "\${AETHER_ROOT_DIR}/shell/zsh/plugins.zsh"
[[ -f "\${AETHER_ROOT_DIR}/shell/zsh/aether.zsh" ]] && source "\${AETHER_ROOT_DIR}/shell/zsh/aether.zsh"
${BLOCK_END}
EOF
)

if [[ ! -f "$TARGET_ZSHRC" ]]; then
    info "No existing ~/.zshrc found. Deploying clean Aether Zsh template..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would create $TARGET_ZSHRC from template"
    else
        sed "s|__AETHER_ROOT_DIR__|${PROJECT_DIR}|g" "${SCRIPT_DIR}/zsh/zshrc.template" > "$TARGET_ZSHRC"
        ok "Created new ~/.zshrc"
    fi
else
    info "Found existing ~/.zshrc. Injecting non-destructive Aether block..."
    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would update Aether block in $TARGET_ZSHRC"
    else
        # Remove legacy one-liner if present
        if grep -q "aether.zsh" "$TARGET_ZSHRC" && ! grep -q "$BLOCK_START" "$TARGET_ZSHRC"; then
            sed -i '/# Aether/d' "$TARGET_ZSHRC"
            sed -i '/aether\.zsh/d' "$TARGET_ZSHRC"
        fi

        # Update or append bounded block
        if grep -q "$BLOCK_START" "$TARGET_ZSHRC"; then
            # Replace existing block
            TMP_FILE="$(mktemp)"
            awk -v start="$BLOCK_START" -v end="$BLOCK_END" -v block="$AETHER_BLOCK" '
                $0 ~ start { printing=0; print block; next }
                $0 ~ end   { printing=1; next }
                printing   { print }
            ' printing=1 "$TARGET_ZSHRC" > "$TMP_FILE"
            mv "$TMP_FILE" "$TARGET_ZSHRC"
            ok "Updated Aether configuration block in ~/.zshrc"
        else
            # Append new block
            echo "" >> "$TARGET_ZSHRC"
            echo "$AETHER_BLOCK" >> "$TARGET_ZSHRC"
            ok "Appended Aether configuration block to ~/.zshrc"
        fi
    fi
fi

# 4. Default Shell Check (Optional & Explicit)
CURRENT_SHELL="$(basename "${SHELL:-unknown}")"
if [[ "$CURRENT_SHELL" != "zsh" ]] && command -v zsh &>/dev/null; then
    ZSH_PATH="$(which zsh)"
    SHOULD_CHSH=0
    if [[ "$PROMPT_CHSH" -eq 1 ]]; then
        SHOULD_CHSH=1
    elif [[ "$NON_INTERACTIVE" -eq 0 ]]; then
        if ask_yes "Your current login shell is '$CURRENT_SHELL'. Change default shell to Zsh ($ZSH_PATH)?" "N"; then
            SHOULD_CHSH=1
        fi
    fi

    if [[ "$SHOULD_CHSH" -eq 1 ]]; then
        if grep -Fxq "$ZSH_PATH" /etc/shells 2>/dev/null; then
            if [[ "$DRY_RUN" -eq 1 ]]; then
                info "[DRY-RUN] Would run: chsh -s $ZSH_PATH"
            else
                info "Changing default shell to $ZSH_PATH (password may be requested)..."
                chsh -s "$ZSH_PATH" && ok "Default shell changed to Zsh" || warn "chsh failed or was cancelled."
            fi
        else
            warn "$ZSH_PATH is not listed in /etc/shells. Skipping chsh."
        fi
    fi
fi

ok "Shell setup completed successfully!"
