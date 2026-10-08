#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# Pixie Glassmorphism SDDM Theme - Restore Script
# ═══════════════════════════════════════════════════════════════
# Restores the original Pixie SDDM theme from backup.
#
# Usage: sudo bash restore.sh [backup_dir]
#   If no backup_dir is specified, uses the most recent backup.
# ═══════════════════════════════════════════════════════════════

set -euo pipefail

THEME_DIR="/usr/share/sddm/themes/pixie"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_BASE="${SOURCE_DIR}/backups"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Pixie Glassmorphism SDDM Theme - Restore${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════${NC}"
echo ""

if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Error: This script must be run as root (use sudo).${NC}"
    exit 1
fi

# Find backup directory
FALLBACK_BACKUP="/home/mustafa-kde/My-ArchScripts/sddm-backup/pixie-original"
FALLBACK_CONFIG="/home/mustafa-kde/My-ArchScripts/sddm-backup/config"

if [[ -n "${1:-}" ]]; then
    BACKUP_DIR="$1"
else
    if [[ -d "${BACKUP_BASE}" ]] && [[ $(ls -1d "${BACKUP_BASE}"/*/ 2>/dev/null | wc -l) -gt 0 ]]; then
        BACKUP_DIR=$(ls -1d "${BACKUP_BASE}"/*/ 2>/dev/null | sort -r | head -1)
    elif [[ -d "${FALLBACK_BACKUP}" ]]; then
        echo -e "${YELLOW}Using initial backup at: ${FALLBACK_BACKUP}${NC}"
        BACKUP_DIR="${FALLBACK_BACKUP}"
    else
        echo -e "${RED}Error: No backups found in ${BACKUP_BASE} or ${FALLBACK_BACKUP}${NC}"
        exit 1
    fi
fi

if [[ ! -d "${BACKUP_DIR}" ]]; then
    echo -e "${RED}Error: Backup directory not found: ${BACKUP_DIR}${NC}"
    exit 1
fi

echo -e "${BLUE}Restoring from:${NC} ${BACKUP_DIR}"
echo ""

# Restore theme files
if [[ -f "${BACKUP_DIR}/Main.qml" ]]; then
    cp -p "${BACKUP_DIR}/Main.qml" "${THEME_DIR}/Main.qml"
    echo -e "${GREEN}  ✓ Restored Main.qml${NC}"
fi
if [[ -f "${BACKUP_DIR}/theme.conf" ]]; then
    cp -p "${BACKUP_DIR}/theme.conf" "${THEME_DIR}/theme.conf"
    echo -e "${GREEN}  ✓ Restored theme.conf${NC}"
fi
if [[ -f "${BACKUP_DIR}/metadata.desktop" ]]; then
    cp -p "${BACKUP_DIR}/metadata.desktop" "${THEME_DIR}/metadata.desktop"
    echo -e "${GREEN}  ✓ Restored metadata.desktop${NC}"
fi
if [[ -d "${BACKUP_DIR}/components" ]]; then
    cp -rp "${BACKUP_DIR}/components/"* "${THEME_DIR}/components/"
    echo -e "${GREEN}  ✓ Restored components/${NC}"
fi

# Restore SDDM config
if [[ -f "${BACKUP_DIR}/sddm.conf" ]]; then
    cp -p "${BACKUP_DIR}/sddm.conf" "/etc/sddm.conf"
    echo -e "${GREEN}  ✓ Restored /etc/sddm.conf${NC}"
elif [[ -f "${FALLBACK_CONFIG}/sddm.conf.backup" ]]; then
    cp -p "${FALLBACK_CONFIG}/sddm.conf.backup" "/etc/sddm.conf"
    echo -e "${GREEN}  ✓ Restored /etc/sddm.conf from initial backup${NC}"
fi
if [[ -d "${BACKUP_DIR}/sddm.conf.d" ]]; then
    cp -rp "${BACKUP_DIR}/sddm.conf.d/"* "/etc/sddm.conf.d/" 2>/dev/null || true
    echo -e "${GREEN}  ✓ Restored /etc/sddm.conf.d/${NC}"
fi

echo ""
echo -e "${GREEN}  Restore complete! Log out or reboot to see the changes.${NC}"
echo ""
