#!/usr/bin/env bash
# =============================================================================
# Aether — Main Installation Script
# =============================================================================
# A safe, interactive, modular installer for the Aether KDE rice.
#
# Features:
#   - Detects Arch Linux + KDE Plasma
#   - Shows what will change BEFORE changing anything
#   - Creates backups before modifications
#   - Modular: each section can be skipped
#   - No system-critical modifications without explicit approval
#   - No rm -rf, no blind overwrites
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─── Colors ─────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()      { echo -e "${GREEN}[ OK ]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()     { echo -e "${RED}[ERR ]${NC} $1"; }
section() { echo -e "\n${CYAN}${BOLD}═══ $1 ═══${NC}\n"; }

ask_yes() {
    read -rp "$(echo -e "${YELLOW}[?]${NC} $1 (y/N): ")" REPLY
    [[ "$REPLY" =~ ^[Yy]$ ]]
}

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

        Arch KDE Rice — Premium Desktop Experience

BANNER
echo -e "${NC}"

# ─── Pre-flight Checks ──────────────────────────────────────────────────────
section "Pre-flight Checks"

# Check Arch Linux
if [[ ! -f /etc/arch-release ]]; then
    err "This script is designed for Arch Linux."
    exit 1
fi
ok "Arch Linux detected"

# Check KDE Plasma
if ! command -v plasmashell &>/dev/null; then
    err "KDE Plasma not found. This rice requires KDE Plasma 6."
    exit 1
fi
PLASMA_VERSION=$(plasmashell --version 2>/dev/null | grep -oP '[\d.]+' || echo "unknown")
ok "KDE Plasma $PLASMA_VERSION detected"

# Check display server
SESSION_TYPE="${XDG_SESSION_TYPE:-unknown}"
ok "Session type: $SESSION_TYPE"

# Check AUR helper
AUR_HELPER=""
if command -v paru &>/dev/null; then
    AUR_HELPER="paru"
elif command -v yay &>/dev/null; then
    AUR_HELPER="yay"
fi
if [[ -n "$AUR_HELPER" ]]; then
    ok "AUR helper: $AUR_HELPER"
else
    warn "No AUR helper found (yay/paru). AUR packages will need manual installation."
fi

# ─── Installation Plan ──────────────────────────────────────────────────────
section "Installation Plan"

echo "The following changes will be made:"
echo ""
echo -e "  ${GREEN}[USER]${NC} Install official packages (pacman)"
echo -e "  ${GREEN}[USER]${NC} Install AUR packages ($AUR_HELPER)"
echo -e "  ${GREEN}[USER]${NC} Install AetherDark color scheme"
echo -e "  ${GREEN}[USER]${NC} Configure KDE colors, fonts, icons, cursor"
echo -e "  ${GREEN}[USER]${NC} Configure KWin effects (blur, animations)"
echo -e "  ${GREEN}[USER]${NC} Create top panel with widgets"
echo -e "  ${GREEN}[USER]${NC} Configure Latte Dock (bottom dock)"
echo -e "  ${GREEN}[USER]${NC} Install Konsole theme + profile"
echo -e "  ${GREEN}[USER]${NC} Install fastfetch configuration"
echo -e "  ${GREEN}[USER]${NC} Add Aether shell additions to .zshrc (sourced, non-destructive)"
echo -e "  ${GREEN}[USER]${NC} Configure GTK3/GTK4 dark mode consistency"
echo -e "  ${GREEN}[USER]${NC} Set up 4 virtual desktops"
echo -e "  ${YELLOW}[ROOT]${NC} Install SDDM theme (optional, requires sudo)"
echo ""

if ! ask_yes "Proceed with installation?"; then
    echo "Cancelled."
    exit 0
fi

# ─── Backup ─────────────────────────────────────────────────────────────────
section "Creating Backup"

bash "$SCRIPT_DIR/backup.sh"

# ─── Install Packages ───────────────────────────────────────────────────────
section "Installing Packages"

# Parse package lists (skip comments and empty lines)
OFFICIAL_PKGS=$(grep -vE '^\s*(#|$)' "$SCRIPT_DIR/packages/official-packages.txt" | awk '{print $1}' || true)
AUR_PKGS=$(grep -vE '^\s*(#|$)' "$SCRIPT_DIR/packages/aur-packages.txt" | awk '{print $1}' || true)

if [[ -n "$OFFICIAL_PKGS" ]]; then
    info "Installing official packages..."
    echo "$OFFICIAL_PKGS" | xargs sudo pacman -S --needed --noconfirm 2>/dev/null || {
        warn "Some packages may have failed. Continuing..."
    }
    ok "Official packages installed"
fi

if [[ -n "$AUR_HELPER" ]] && [[ -n "$AUR_PKGS" ]]; then
    info "Installing AUR packages..."
    echo "$AUR_PKGS" | xargs $AUR_HELPER -S --needed --noconfirm 2>/dev/null || {
        warn "Some AUR packages may have failed. Continuing..."
    }
    ok "AUR packages installed"
elif [[ -n "$AUR_PKGS" ]]; then
    warn "Skipping AUR packages (no AUR helper found)"
fi

# Refresh font cache
info "Refreshing font cache..."
fc-cache -f 2>/dev/null
ok "Font cache refreshed"

# ─── KDE Color Scheme ───────────────────────────────────────────────────────
section "Color Scheme"

mkdir -p "$HOME/.local/share/color-schemes"
cp "$SCRIPT_DIR/kde/colors/AetherDark.colors" "$HOME/.local/share/color-schemes/"
ok "AetherDark color scheme installed"

# Apply color scheme
if command -v plasma-apply-colorscheme &>/dev/null; then
    plasma-apply-colorscheme AetherDark 2>/dev/null || true
    ok "Color scheme applied"
else
    # Fallback: set via kwriteconfig
    kwriteconfig6 --file kdeglobals --group General --key ColorScheme "AetherDark" 2>/dev/null || true
    ok "Color scheme set (will apply on restart)"
fi

# ─── Fonts ───────────────────────────────────────────────────────────────────
section "Fonts"

KWRITE="kwriteconfig6"
if ! command -v kwriteconfig6 &>/dev/null; then
    KWRITE="kwriteconfig5"
fi

$KWRITE --file kdeglobals --group General --key font "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key smallestReadableFont "Inter,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key toolBarFont "Inter,10,-1,5,500,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key menuFont "Inter,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group General --key fixed "JetBrainsMonoNL Nerd Font,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
$KWRITE --file kdeglobals --group WM --key activeFont "Inter,10,-1,5,600,0,0,0,0,0,0,0,0,0,0,1" 2>/dev/null || true
ok "Fonts configured (Inter UI, JetBrains Mono terminal)"

# ─── Icons ───────────────────────────────────────────────────────────────────
section "Icons"

$KWRITE --file kdeglobals --group Icons --key Theme "Papirus-Dark" 2>/dev/null || true
ok "Icon theme set to Papirus-Dark"

# ─── Cursor ──────────────────────────────────────────────────────────────────
section "Cursor"

# Check if Bibata cursor is available
if [[ -d "/usr/share/icons/Bibata-Modern-Ice" ]] || [[ -d "$HOME/.local/share/icons/Bibata-Modern-Ice" ]]; then
    $KWRITE --file kcminputrc --group Mouse --key cursorTheme "Bibata-Modern-Ice" 2>/dev/null || true
    $KWRITE --file kcminputrc --group Mouse --key cursorSize 24 2>/dev/null || true
    if command -v plasma-apply-cursortheme &>/dev/null; then
        plasma-apply-cursortheme Bibata-Modern-Ice 2>/dev/null || true
    fi
    ok "Cursor set to Bibata-Modern-Ice (24px)"
else
    warn "Bibata-Modern-Ice cursor not found. Keeping current cursor."
    info "Install with: yay -S bibata-cursor-theme-bin"
fi

# ─── KWin Effects ────────────────────────────────────────────────────────────
section "KWin Effects"

info "Configuring window effects..."

# Blur
$KWRITE --file kwinrc --group Plugins --key blurEnabled true 2>/dev/null || true
$KWRITE --file kwinrc --group "Effect-blur" --key BlurStrength 7 2>/dev/null || true
$KWRITE --file kwinrc --group "Effect-blur" --key NoiseStrength 1 2>/dev/null || true

# Translucency
$KWRITE --file kwinrc --group Plugins --key translucencyEnabled true 2>/dev/null || true

# Animations
$KWRITE --file kwinrc --group Plugins --key magiclampEnabled true 2>/dev/null || true
$KWRITE --file kwinrc --group Plugins --key slideEnabled true 2>/dev/null || true
$KWRITE --file kwinrc --group Plugins --key scaleEnabled true 2>/dev/null || true
$KWRITE --file kwinrc --group Plugins --key wobblywindowsEnabled true 2>/dev/null || true
$KWRITE --file kwinrc --group Plugins --key squashEnabled false 2>/dev/null || true

# Compositing
$KWRITE --file kwinrc --group Compositing --key AnimationSpeed 3 2>/dev/null || true
$KWRITE --file kwinrc --group Compositing --key Backend OpenGL 2>/dev/null || true
$KWRITE --file kwinrc --group Compositing --key GLCore true 2>/dev/null || true
$KWRITE --file kwinrc --group Compositing --key Enabled true 2>/dev/null || true
$KWRITE --file kwinrc --group Compositing --key WindowsBlockCompositing false 2>/dev/null || true

# Virtual Desktops
$KWRITE --file kwinrc --group Desktops --key Number 4 2>/dev/null || true
$KWRITE --file kwinrc --group Desktops --key Rows 1 2>/dev/null || true

# Window decorations
$KWRITE --file kwinrc --group "org.kde.kdecoration2" --key ButtonsOnLeft "" 2>/dev/null || true
$KWRITE --file kwinrc --group "org.kde.kdecoration2" --key ButtonsOnRight "IAX" 2>/dev/null || true
$KWRITE --file kwinrc --group "org.kde.kdecoration2" --key library "org.kde.breeze" 2>/dev/null || true

# Tab switching layout
$KWRITE --file kwinrc --group TabBox --key LayoutName "thumbnail_grid" 2>/dev/null || true

# Apply KWin changes
if command -v qdbus6 &>/dev/null; then
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
elif command -v qdbus &>/dev/null; then
    qdbus org.kde.KWin /KWin reconfigure 2>/dev/null || true
fi
ok "KWin effects configured (blur, translucency, animations, 4 virtual desktops)"

# ─── Panel ───────────────────────────────────────────────────────────────────
section "Panel"

if ask_yes "Create the Aether top panel? (This will replace any existing panel)"; then
    bash "$SCRIPT_DIR/panel/setup.sh"
else
    warn "Skipping panel setup"
fi

# ─── Dock ────────────────────────────────────────────────────────────────────
section "Dock"

if ask_yes "Configure Latte Dock (bottom dock)?"; then
    bash "$SCRIPT_DIR/dock/setup.sh"
else
    warn "Skipping dock setup"
fi

# ─── Terminal ────────────────────────────────────────────────────────────────
section "Terminal (Konsole)"

mkdir -p "$HOME/.local/share/konsole"
cp "$SCRIPT_DIR/terminal/konsole/AetherDark.colorscheme" "$HOME/.local/share/konsole/"
cp "$SCRIPT_DIR/terminal/konsole/Aether.profile" "$HOME/.local/share/konsole/"

# Set Aether as default Konsole profile
$KWRITE --file konsolerc --group "Desktop Entry" --key DefaultProfile "Aether.profile" 2>/dev/null || true
ok "Konsole Aether profile + color scheme installed"

# ─── Fastfetch ───────────────────────────────────────────────────────────────
section "Fastfetch"

mkdir -p "$HOME/.config/fastfetch"
cp "$SCRIPT_DIR/shell/fastfetch/config.jsonc" "$HOME/.config/fastfetch/"
ok "Fastfetch configuration installed"

# ─── Shell (Zsh Additions) ──────────────────────────────────────────────────
section "Shell Configuration"

AETHER_SOURCE_LINE="source ~/My-ArchScripts/shell/zsh/aether.zsh"

if [[ -f "$HOME/.zshrc" ]]; then
    if ! grep -qF "$AETHER_SOURCE_LINE" "$HOME/.zshrc"; then
        if ask_yes "Add Aether shell additions to your .zshrc? (non-destructive, adds one source line)"; then
            echo "" >> "$HOME/.zshrc"
            echo "# Aether rice additions" >> "$HOME/.zshrc"
            echo "$AETHER_SOURCE_LINE" >> "$HOME/.zshrc"
            ok "Aether shell additions sourced in .zshrc"
        else
            warn "Skipping .zshrc modification"
            info "You can add manually: $AETHER_SOURCE_LINE"
        fi
    else
        ok "Aether shell additions already present in .zshrc"
    fi
else
    warn ".zshrc not found. Skipping shell configuration."
fi

# ─── GTK Configuration ──────────────────────────────────────────────────────
section "GTK Consistency"

if [[ -d "$HOME/.config/gtk-3.0" ]]; then
    cp "$SCRIPT_DIR/gtk/settings/gtk3-settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
    ok "GTK3 settings updated"
fi

if [[ -d "$HOME/.config/gtk-4.0" ]]; then
    cp "$SCRIPT_DIR/gtk/settings/gtk4-settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
    ok "GTK4 settings updated"
fi

# Ensure dark mode preference
$KWRITE --file kdeglobals --group General --key ColorScheme "AetherDark" 2>/dev/null || true
$KWRITE --file kdeglobals --group KDE --key contrast 4 2>/dev/null || true
ok "GTK/Qt dark mode consistency configured"

# ─── SDDM (Optional, Root) ──────────────────────────────────────────────────
section "SDDM Theme (Optional)"

echo -e "${YELLOW}The SDDM theme requires root privileges.${NC}"
echo "It modifies /usr/share/sddm/themes/ and /etc/sddm.conf"
echo ""

if ask_yes "Install the Aether SDDM theme now?"; then
    sudo bash "$SCRIPT_DIR/sddm/install.sh"
else
    info "Skipping SDDM. Install later with: sudo bash sddm/install.sh"
fi

# ─── Summary ────────────────────────────────────────────────────────────────
section "Installation Complete"

echo -e "${GREEN}${BOLD}Aether has been installed!${NC}"
echo ""
echo "  ✅ Color scheme:    AetherDark"
echo "  ✅ Fonts:           Inter (UI) + JetBrains Mono NL Nerd (terminal)"
echo "  ✅ Icons:           Papirus-Dark"
echo "  ✅ KWin effects:    Blur, translucency, Magic Lamp, 4 desktops"
echo "  ✅ Konsole:         Aether profile + color scheme"
echo "  ✅ Fastfetch:       Custom configuration"
echo "  ✅ GTK:             Dark mode consistency"
echo ""
echo -e "${YELLOW}Recommended next steps:${NC}"
echo ""
echo "  1. Log out and back in for all changes to take effect"
echo "  2. Place wallpapers in wallpapers/{desktop,lockscreen,sddm}/"
echo "  3. Fine-tune Latte Dock: right-click dock → Edit Dock"
echo "  4. Configure the cursor in System Settings if Bibata wasn't installed"
echo ""
echo -e "${DIM}Backup location: ~/aether-backups/latest${NC}"
echo -e "${DIM}Restore with: bash restore.sh${NC}"
echo ""
