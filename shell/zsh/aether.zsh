# =============================================================================
# Aether Ricing Project — Zsh Additions
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# This file is designed to be SOURCED from ~/.zshrc, never to overwrite it.
# It resolves its own location dynamically so it works from any clone directory.
# =============================================================================

# Resolve repository root directory dynamically
AETHER_ROOT_DIR="${AETHER_ROOT_DIR:-${${(%):-%N}:A:h:h:h}}"

# --- Aether Rice Aliases ---
if [[ -d "$AETHER_ROOT_DIR" ]]; then
    alias rice-update="bash \"${AETHER_ROOT_DIR}/update.sh\""
    alias rice-backup="bash \"${AETHER_ROOT_DIR}/backup.sh\""
    alias rice-restore="bash \"${AETHER_ROOT_DIR}/restore.sh\""
fi

# --- Enhanced ls with eza (if available) ---
if command -v eza &>/dev/null; then
    alias ll="eza -la --icons --git --group-directories-first"
    alias lt="eza --tree --icons --level=2 --group-directories-first"
    alias la="eza -a --icons --group-directories-first"
fi

# --- Useful utilities ---
alias ..="cd .."
alias ...="cd ../.."
alias grep="grep --color=auto"
alias df="df -h"
alias du="du -h"
alias free="free -h"
alias mkdir="mkdir -pv"

# --- System & Desktop Shortcuts ---
alias sysinfo="fastfetch"
alias reload-kwin="qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || qdbus org.kde.KWin /KWin reconfigure"
alias reload-plasma="systemctl --user restart plasma-plasmashell.service 2>/dev/null || (kquitapp6 plasmashell 2>/dev/null && kstart6 plasmashell &>/dev/null &)"
