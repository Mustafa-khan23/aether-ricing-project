#!/usr/bin/env bash
# =============================================================================
# Aether — Update Script
# =============================================================================
# Pulls latest changes from git and re-applies configuration.
# Does NOT re-install packages or modify SDDM.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()    { echo -e "${GREEN}[ OK ]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }

echo ""
echo "Aether — Update"
echo ""

# Pull latest if this is a git repo
if [[ -d "$SCRIPT_DIR/.git" ]]; then
    info "Pulling latest changes..."
    cd "$SCRIPT_DIR"
    git pull --ff-only 2>/dev/null && ok "Repository updated" || warn "Git pull failed (conflicts?)"
    cd - >/dev/null
else
    info "Not a git repository. Applying current local files."
fi

# Re-apply color scheme
info "Updating color scheme..."
mkdir -p "$HOME/.local/share/color-schemes"
cp "$SCRIPT_DIR/kde/colors/AetherDark.colors" "$HOME/.local/share/color-schemes/"
ok "Color scheme updated"

# Re-apply Konsole theme
info "Updating Konsole theme..."
mkdir -p "$HOME/.local/share/konsole"
cp "$SCRIPT_DIR/terminal/konsole/AetherDark.colorscheme" "$HOME/.local/share/konsole/"
cp "$SCRIPT_DIR/terminal/konsole/Aether.profile" "$HOME/.local/share/konsole/"
ok "Konsole theme updated"

# Re-apply fastfetch
info "Updating fastfetch configuration..."
mkdir -p "$HOME/.config/fastfetch"
cp "$SCRIPT_DIR/shell/fastfetch/config.jsonc" "$HOME/.config/fastfetch/"
ok "Fastfetch config updated"

# Re-apply GTK settings
info "Updating GTK settings..."
[[ -d "$HOME/.config/gtk-3.0" ]] && cp "$SCRIPT_DIR/gtk/settings/gtk3-settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
[[ -d "$HOME/.config/gtk-4.0" ]] && cp "$SCRIPT_DIR/gtk/settings/gtk4-settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
ok "GTK settings updated"

# Re-apply fonts & cursor
info "Ensuring fonts & cursor settings..."
[[ -x "$SCRIPT_DIR/fonts/install.sh" ]] && bash "$SCRIPT_DIR/fonts/install.sh" >/dev/null 2>&1 || true

# Re-apply dock layout
if [[ -f "$SCRIPT_DIR/dock/config/Aether.layout.latte" ]]; then
    mkdir -p "$HOME/.config/latte"
    cp "$SCRIPT_DIR/dock/config/Aether.layout.latte" "$HOME/.config/latte/"
fi

# Reconfigure KWin
info "Reconfiguring KWin..."
if command -v qdbus6 &>/dev/null; then
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
elif command -v qdbus &>/dev/null; then
    qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true
fi
ok "KWin reconfigured"

echo ""
ok "Aether update complete!"
warn "Log out and back in if colors/fonts don't update immediately."
echo ""
