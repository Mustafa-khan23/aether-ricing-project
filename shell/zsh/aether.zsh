# =============================================================================
# Aether Ricing Project — Zsh Additions
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# This file is designed to be SOURCED from ~/.zshrc, never to overwrite it.
# It resolves its own location dynamically so it works from any clone directory.
# =============================================================================

# Resolve repository root directory dynamically
AETHER_ROOT_DIR="${AETHER_ROOT_DIR:-${${(%):-%N}:A:h:h:h}}"

# ─── Aether Rice Shortcuts ──────────────────────────────────────────────────
if [[ -d "$AETHER_ROOT_DIR" ]]; then
    alias rice-update="bash \"${AETHER_ROOT_DIR}/update.sh\""
    alias rice-backup="bash \"${AETHER_ROOT_DIR}/backup.sh\""
    alias rice-restore="bash \"${AETHER_ROOT_DIR}/restore.sh\""
    alias rice-terminal="bash \"${AETHER_ROOT_DIR}/terminal/setup.sh\""
    alias rice-shell="bash \"${AETHER_ROOT_DIR}/shell/setup.sh\""
    alias rice-reset="bash \"${AETHER_ROOT_DIR}/scripts/utilities/reset-component.sh\""
    alias rice-doctor="bash \"${AETHER_ROOT_DIR}/scripts/utilities/health-check.sh\""
fi

# ─── Enhanced ls with eza (if available) ────────────────────────────────────
if command -v eza &>/dev/null; then
    alias ls="eza --icons --group-directories-first"
    alias ll="eza -la --icons --git --group-directories-first"
    alias lt="eza --tree --icons --level=2 --group-directories-first"
    alias la="eza -a --icons --group-directories-first"
fi

# ─── Enhanced cat with bat (if available) ───────────────────────────────────
if command -v bat &>/dev/null; then
    alias cat="bat --paging=never"
    alias preview="bat"
    export BAT_THEME="DarkNeon"
fi

# ─── Smart Directory Navigation with zoxide ─────────────────────────────────
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# ─── Fuzzy Finder (fzf) with Aether Palette ─────────────────────────────────
if command -v fzf &>/dev/null; then
    export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --prompt='❯ ' --pointer='▶' --marker='✓' \
--color=bg+:#121626,bg:#0C0F1C,spinner:#00D4FF,hl:#00D4FF,fg:#F5F8FF,header:#00D4FF,info:#AFB6C8,pointer:#00D4FF,marker:#46C476,fg+:#F5F8FF,prompt:#00D4FF,hl+:#3CE6FF"

    # Load shell keybindings and fuzzy completions
    if fzf --zsh &>/dev/null; then
        eval "$(fzf --zsh)"
    elif [[ -f "/usr/share/fzf/key-bindings.zsh" ]]; then
        source "/usr/share/fzf/key-bindings.zsh"
        [[ -f "/usr/share/fzf/completion.zsh" ]] && source "/usr/share/fzf/completion.zsh"
    fi
fi

# ─── Standard Navigation & Safety Aliases ───────────────────────────────────
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias grep="grep --color=auto"
alias df="df -h"
alias du="du -h"
alias free="free -h"
alias mkdir="mkdir -pv"
alias cp="cp -iv"
alias mv="mv -iv"

# ─── System & Desktop Shortcuts ─────────────────────────────────────────────
alias sysinfo="fastfetch"
alias neofetch="fastfetch"
alias reload-kwin="qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || qdbus org.kde.KWin /KWin reconfigure"
alias reload-plasma="systemctl --user restart plasma-plasmashell.service 2>/dev/null || (kquitapp6 plasmashell 2>/dev/null && kstart6 plasmashell &>/dev/null &)"
