#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# SDDM Configuration Conflict Fixer — Pixie Glassmorphism Theme
# ═══════════════════════════════════════════════════════════════
# Fixes three configuration conflicts that prevent the Antigravity-
# created glassmorphism theme from applying:
#
#   1. /etc/sddm.conf           → Current=aether  →  Current=pixie
#   2. /etc/sddm.conf.d/aether-theme.conf  → REMOVED (drop-in conflict)
#   3. /usr/share/sddm/themes/pixie/metadata.desktop  → glassmorphism v4.0
#   4. /usr/share/sddm/themes/pixie/theme.conf         → glassmorphism config
#
# What is NOT changed:
#   - /etc/sddm.conf.d/numlock.conf  (unrelated, preserved)
#   - All QML files, components, assets already installed in pixie/
#
# Usage: sudo bash fix-conflicts.sh
# ═══════════════════════════════════════════════════════════════

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
NC='\033[0m'

THEME_DIR="/usr/share/sddm/themes/pixie"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="/home/mustafa-kde/My-ArchScripts/sddm-backup/backup_$(date +%Y%m%d_%H%M%S)"

echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  SDDM Configuration Conflict Fixer${NC}"
echo -e "${CYAN}  Applying: Pixie Glassmorphism v4.0${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo ""

# ── Guard: must run as root ──
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Error: Run with sudo:  sudo bash fix-conflicts.sh${NC}"
    exit 1
fi

# ── Guard: verify source metadata and theme.conf exist ──
if [[ ! -f "${SOURCE_DIR}/metadata.desktop" ]] || [[ ! -f "${SOURCE_DIR}/theme.conf" ]]; then
    echo -e "${RED}Error: metadata.desktop or theme.conf not found in ${SOURCE_DIR}${NC}"
    echo -e "${RED}Run this script from the sddm-glassmorphism/ directory.${NC}"
    exit 1
fi

# ── Guard: verify theme files are already installed ──
if [[ ! -f "${THEME_DIR}/Main.qml" ]]; then
    echo -e "${RED}Error: ${THEME_DIR}/Main.qml not found.${NC}"
    echo -e "${RED}Run install.sh first to install the theme files.${NC}"
    exit 1
fi

# ─────────────────────────────────────────────────────
# STEP 1: Backup
# ─────────────────────────────────────────────────────
echo -e "${BLUE}[1/4]${NC} Creating backup..."
mkdir -p "${BACKUP_DIR}/conf.d"
mkdir -p "${BACKUP_DIR}/pixie-theme"

[[ -f /etc/sddm.conf ]] && cp -p /etc/sddm.conf "${BACKUP_DIR}/sddm.conf"
[[ -f /etc/sddm.conf.d/aether-theme.conf ]] && cp -p /etc/sddm.conf.d/aether-theme.conf "${BACKUP_DIR}/conf.d/aether-theme.conf"
[[ -f /etc/sddm.conf.d/numlock.conf ]] && cp -p /etc/sddm.conf.d/numlock.conf "${BACKUP_DIR}/conf.d/numlock.conf"
[[ -f "${THEME_DIR}/metadata.desktop" ]] && cp -p "${THEME_DIR}/metadata.desktop" "${BACKUP_DIR}/pixie-theme/metadata.desktop"
[[ -f "${THEME_DIR}/theme.conf" ]] && cp -p "${THEME_DIR}/theme.conf" "${BACKUP_DIR}/pixie-theme/theme.conf"

chown -R mustafa-kde:mustafa-kde "${BACKUP_DIR}"
echo -e "${GREEN}  ✓ Backup saved to: ${BACKUP_DIR}${NC}"

# ─────────────────────────────────────────────────────
# STEP 2: Fix /etc/sddm.conf — set Current=pixie
# ─────────────────────────────────────────────────────
echo -e "${BLUE}[2/4]${NC} Fixing /etc/sddm.conf (Current=aether → Current=pixie)..."

cat > /etc/sddm.conf << 'SDDM_CONF'
[Theme]
Current=pixie
SDDM_CONF

chmod 644 /etc/sddm.conf
echo -e "${GREEN}  ✓ /etc/sddm.conf updated${NC}"

# ─────────────────────────────────────────────────────
# STEP 3: Remove the conflicting aether-theme.conf drop-in
# ─────────────────────────────────────────────────────
echo -e "${BLUE}[3/4]${NC} Removing conflicting drop-in /etc/sddm.conf.d/aether-theme.conf..."

if [[ -f /etc/sddm.conf.d/aether-theme.conf ]]; then
    rm /etc/sddm.conf.d/aether-theme.conf
    echo -e "${GREEN}  ✓ Removed aether-theme.conf${NC}"
else
    echo -e "${YELLOW}  ⚠ aether-theme.conf not found (already removed?)${NC}"
fi

echo -e "${GREEN}  ✓ numlock.conf preserved (unrelated setting)${NC}"

# ─────────────────────────────────────────────────────
# STEP 4: Update theme metadata and config in pixie/
# ─────────────────────────────────────────────────────
echo -e "${BLUE}[4/4]${NC} Updating pixie theme metadata and config..."

cp "${SOURCE_DIR}/metadata.desktop" "${THEME_DIR}/metadata.desktop"
cp "${SOURCE_DIR}/theme.conf" "${THEME_DIR}/theme.conf"
chmod 644 "${THEME_DIR}/metadata.desktop"
chmod 644 "${THEME_DIR}/theme.conf"

echo -e "${GREEN}  ✓ metadata.desktop updated (v3.0 → v4.0 Glassmorphism)${NC}"
echo -e "${GREEN}  ✓ theme.conf updated (glassmorphism palette)${NC}"

# ─────────────────────────────────────────────────────
# VALIDATION
# ─────────────────────────────────────────────────────
echo ""
echo -e "${CYAN}── Validation ────────────────────────────────────${NC}"

errors=0
warnings=0

# sddm.conf must point to pixie
current_theme=$(grep -Po "(?<=^Current=).+" /etc/sddm.conf 2>/dev/null || echo "")
if [[ "$current_theme" == "pixie" ]]; then
    echo -e "${GREEN}  ✓ /etc/sddm.conf → Current=pixie${NC}"
else
    echo -e "${RED}  ✗ /etc/sddm.conf → Current=${current_theme} (expected pixie)${NC}"
    ((errors++))
fi

# aether-theme.conf must be gone
if [[ ! -f /etc/sddm.conf.d/aether-theme.conf ]]; then
    echo -e "${GREEN}  ✓ aether-theme.conf removed${NC}"
else
    echo -e "${RED}  ✗ aether-theme.conf still exists${NC}"
    ((errors++))
fi

# numlock.conf must still be there
if [[ -f /etc/sddm.conf.d/numlock.conf ]]; then
    echo -e "${GREEN}  ✓ numlock.conf preserved${NC}"
else
    echo -e "${YELLOW}  ⚠ numlock.conf missing (was it already gone?)${NC}"
    ((warnings++))
fi

# Theme files
for f in Main.qml metadata.desktop theme.conf components/Clock.qml components/PowerBar.qml; do
    if [[ -f "${THEME_DIR}/${f}" ]]; then
        echo -e "${GREEN}  ✓ ${THEME_DIR}/${f}${NC}"
    else
        echo -e "${RED}  ✗ MISSING: ${THEME_DIR}/${f}${NC}"
        ((errors++))
    fi
done

# Assets (warnings only)
for f in assets/background.jpg assets/fonts/FlexRounded-R.ttf assets/fonts/MaterialDesignIcons.ttf; do
    if [[ -f "${THEME_DIR}/${f}" ]]; then
        echo -e "${GREEN}  ✓ ${THEME_DIR}/${f}${NC}"
    else
        echo -e "${YELLOW}  ⚠ ${THEME_DIR}/${f} missing${NC}"
        ((warnings++))
    fi
done

# Verify metadata version
meta_version=$(grep "^Version=" "${THEME_DIR}/metadata.desktop" 2>/dev/null | cut -d= -f2)
if [[ "$meta_version" == "4.0" ]]; then
    echo -e "${GREEN}  ✓ metadata.desktop Version=4.0 (Glassmorphism)${NC}"
else
    echo -e "${RED}  ✗ metadata.desktop Version=${meta_version} (expected 4.0)${NC}"
    ((errors++))
fi

# Check PAM/authentication
if [[ -f /etc/pam.d/sddm ]]; then
    echo -e "${GREEN}  ✓ /etc/pam.d/sddm exists (authentication intact)${NC}"
else
    echo -e "${YELLOW}  ⚠ /etc/pam.d/sddm not found (may affect authentication)${NC}"
    ((warnings++))
fi

# Check SDDM binary
if command -v sddm &>/dev/null; then
    echo -e "${GREEN}  ✓ sddm binary found: $(command -v sddm)${NC}"
else
    echo -e "${RED}  ✗ sddm binary not found${NC}"
    ((errors++))
fi

# Summary
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
if [[ $errors -eq 0 ]]; then
    echo -e "${GREEN}  ✓ All conflicts resolved. ${warnings} warning(s).${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${YELLOW}Theme is now active. To see it:${NC}"
    echo -e "    • Reboot your system (recommended)"
    echo ""
    echo -e "  ${YELLOW}Preview without rebooting:${NC}"
    echo -e "    sddm-greeter-qt6 --test-mode --theme ${THEME_DIR}"
    echo ""
    echo -e "  ${YELLOW}Restore if needed:${NC}"
    echo -e "    sudo bash ${SOURCE_DIR}/restore.sh"
    echo ""
else
    echo -e "${RED}  ✗ ${errors} error(s) — review output above${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
    exit 1
fi
