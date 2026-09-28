# =============================================================================
# Aether — Zsh Additions
# =============================================================================
# This file is SOURCED from .zshrc, never replaces it.
# Add to .zshrc:  source ~/My-ArchScripts/shell/zsh/aether.zsh
# =============================================================================

# --- Aether Rice Aliases ---
alias rice-update="bash ~/My-ArchScripts/update.sh"
alias rice-backup="bash ~/My-ArchScripts/backup.sh"
alias rice-restore="bash ~/My-ArchScripts/restore.sh"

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

# --- System shortcuts ---
alias sysinfo="fastfetch"
alias reload-kde="qdbus org.kde.KWin /KWin reconfigure"
alias reload-plasma="plasmashell --replace &>/dev/null & disown"

# --- Fastfetch on new terminal (replace macchina) ---
# Uncomment the line below to use fastfetch instead of macchina:
# fastfetch --config ~/My-ArchScripts/shell/fastfetch/config.jsonc
