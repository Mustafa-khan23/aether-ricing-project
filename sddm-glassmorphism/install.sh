#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# Pixie Glassmorphism SDDM Theme - Installer
# ═══════════════════════════════════════════════════════════════
# This script installs the glassmorphism theme into the existing
# pixie theme directory and activates it as the SDDM theme.
#
# It creates timestamped backups of all modified files.
#
# Usage: sudo bash install.sh
# ═══════════════════════════════════════════════════════════════

set -euo pipefail

THEME_DIR="/usr/share/sddm/themes/pixie"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="${SOURCE_DIR}/backups/$(date +%Y%m%d_%H%M%S)"
SDDM_CONF="/etc/sddm.conf"
SDDM_CONF_D="/etc/sddm.conf.d"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Pixie Glassmorphism SDDM Theme Installer${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo ""

# Check root
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Error: This script must be run as root (use sudo).${NC}"
    exit 1
fi

# Verify source files exist
if [[ ! -f "${SOURCE_DIR}/Main.qml" ]]; then
    echo -e "${RED}Error: Main.qml not found in ${SOURCE_DIR}${NC}"
    exit 1
fi

# Verify SDDM is installed
if ! command -v sddm &>/dev/null; then
    echo -e "${RED}Error: SDDM is not installed.${NC}"
    exit 1
fi

# Verify target theme directory exists
if [[ ! -d "${THEME_DIR}" ]]; then
    echo -e "${YELLOW}Warning: Pixie theme directory not found. Creating it...${NC}"
    mkdir -p "${THEME_DIR}/assets/fonts"
    mkdir -p "${THEME_DIR}/components"
fi

# ── Step 1: Create Backup ──
echo -e "${BLUE}[1/4]${NC} Creating backup..."
mkdir -p "${BACKUP_DIR}"

if [[ -f "${THEME_DIR}/Main.qml" ]]; then
    cp -p "${THEME_DIR}/Main.qml" "${BACKUP_DIR}/Main.qml"
fi
if [[ -f "${THEME_DIR}/theme.conf" ]]; then
    cp -p "${THEME_DIR}/theme.conf" "${BACKUP_DIR}/theme.conf"
fi
if [[ -f "${THEME_DIR}/metadata.desktop" ]]; then
    cp -p "${THEME_DIR}/metadata.desktop" "${BACKUP_DIR}/metadata.desktop"
fi
if [[ -d "${THEME_DIR}/components" ]]; then
    cp -rp "${THEME_DIR}/components" "${BACKUP_DIR}/components"
fi
if [[ -f "${SDDM_CONF}" ]]; then
    cp -p "${SDDM_CONF}" "${BACKUP_DIR}/sddm.conf"
fi
if [[ -d "${SDDM_CONF_D}" ]]; then
    cp -rp "${SDDM_CONF_D}" "${BACKUP_DIR}/sddm.conf.d"
fi

echo -e "${GREEN}  ✓ Backup saved to: ${BACKUP_DIR}${NC}"

# ── Step 2: Install Theme Files ──
echo -e "${BLUE}[2/4]${NC} Installing theme files..."

cp "${SOURCE_DIR}/Main.qml" "${THEME_DIR}/Main.qml"
cp "${SOURCE_DIR}/theme.conf" "${THEME_DIR}/theme.conf"
cp "${SOURCE_DIR}/metadata.desktop" "${THEME_DIR}/metadata.desktop"
cp "${SOURCE_DIR}/components/Clock.qml" "${THEME_DIR}/components/Clock.qml"
cp "${SOURCE_DIR}/components/PowerBar.qml" "${THEME_DIR}/components/PowerBar.qml"

if [[ -f "${SOURCE_DIR}/screenshot.png" ]]; then
    cp "${SOURCE_DIR}/screenshot.png" "${THEME_DIR}/screenshot.png"
fi

# Copy assets only if they exist in source
if [[ -d "${SOURCE_DIR}/assets" ]]; then
    cp -rp "${SOURCE_DIR}/assets/"* "${THEME_DIR}/assets/" 2>/dev/null || true
fi

# Set correct permissions
chmod 644 "${THEME_DIR}/Main.qml"
chmod 644 "${THEME_DIR}/theme.conf"
chmod 644 "${THEME_DIR}/metadata.desktop"
chmod 644 "${THEME_DIR}/components/"*.qml
chmod -R a+r "${THEME_DIR}"
find "${THEME_DIR}" -type d -exec chmod 755 {} \;

echo -e "${GREEN}  ✓ Theme files installed${NC}"

# ── Step 3: Set Pixie as Active Theme ──
echo -e "${BLUE}[3/4]${NC} Setting pixie as active SDDM theme..."

# Update /etc/sddm.conf
cat > "${SDDM_CONF}" << EOF
[Theme]
Current=pixie
EOF

# Update or create sddm.conf.d entry
mkdir -p "${SDDM_CONF_D}"
# Remove any theme overrides from conf.d
for f in "${SDDM_CONF_D}"/*.conf; do
    if [[ -f "$f" ]] && grep -q "^\[Theme\]" "$f" 2>/dev/null; then
        # Check if it's a theme-only file
        local_sections=$(grep -c "^\[" "$f" 2>/dev/null || echo "0")
        if [[ "$local_sections" -le 1 ]] && grep -q "Current=" "$f" 2>/dev/null; then
            rm -f "$f"
            echo -e "${YELLOW}  Removed conflicting theme config: $(basename $f)${NC}"
        else
            sed -i '/^\[Theme\]/,/^\[/{/Current=/d}' "$f"
        fi
    fi
done

echo -e "${GREEN}  ✓ SDDM configured to use pixie theme${NC}"

# ── Step 4: Validate ──
echo -e "${BLUE}[4/4]${NC} Validating installation..."

errors=0

if [[ ! -f "${THEME_DIR}/Main.qml" ]]; then
    echo -e "${RED}  ✗ Main.qml missing${NC}"; ((errors++))
fi
if [[ ! -f "${THEME_DIR}/theme.conf" ]]; then
    echo -e "${RED}  ✗ theme.conf missing${NC}"; ((errors++))
fi
if [[ ! -f "${THEME_DIR}/metadata.desktop" ]]; then
    echo -e "${RED}  ✗ metadata.desktop missing${NC}"; ((errors++))
fi
if [[ ! -f "${THEME_DIR}/components/Clock.qml" ]]; then
    echo -e "${RED}  ✗ Clock.qml missing${NC}"; ((errors++))
fi
if [[ ! -f "${THEME_DIR}/components/PowerBar.qml" ]]; then
    echo -e "${RED}  ✗ PowerBar.qml missing${NC}"; ((errors++))
fi
if [[ ! -f "${THEME_DIR}/assets/background.jpg" ]]; then
    echo -e "${YELLOW}  ⚠ background.jpg missing (theme will use fallback color)${NC}"
fi
if [[ ! -f "${THEME_DIR}/assets/fonts/FlexRounded-R.ttf" ]]; then
    echo -e "${YELLOW}  ⚠ FlexRounded fonts missing (theme will use system font)${NC}"
fi
if [[ ! -f "${THEME_DIR}/assets/fonts/MaterialDesignIcons.ttf" ]]; then
    echo -e "${YELLOW}  ⚠ MaterialDesignIcons.ttf missing (icons may not render)${NC}"
fi

# Check Qt5 GraphicalEffects is available
if ! find /usr/lib -name "FastBlur.qml" -path "*/QtGraphicalEffects/*" 2>/dev/null | grep -q .; then
    echo -e "${YELLOW}  ⚠ qt5-graphicaleffects not found - blur effects may not work${NC}"
    echo -e "${YELLOW}    Install with: sudo pacman -S qt5-graphicaleffects${NC}"
fi

if [[ $errors -eq 0 ]]; then
    echo -e "${GREEN}  ✓ All files validated successfully${NC}"
else
    echo -e "${RED}  ✗ ${errors} error(s) found${NC}"
fi

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Installation complete!${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${YELLOW}To see the new theme:${NC}"
echo -e "    • Log out of your session, OR"
echo -e "    • Reboot your system"
echo ""
echo -e "  ${YELLOW}To preview (without logging out):${NC}"
echo -e "    sddm-greeter --test-mode --theme ${THEME_DIR}"
echo ""
echo -e "  ${YELLOW}To restore the previous theme:${NC}"
echo -e "    sudo bash ${SOURCE_DIR}/restore.sh"
echo ""
echo -e "  ${YELLOW}Backup location:${NC}"
echo -e "    ${BACKUP_DIR}"
echo ""
