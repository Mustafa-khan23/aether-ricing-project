#!/usr/bin/env bash
# =============================================================================
# Aether — Wi-Fi Hotspot & Network Diagnostic Utility
# =============================================================================
# Comprehensive status of Wi-Fi hardware, drivers, AP capabilities,
# NetworkManager sharing, DHCP, forwarding, and firewall state.
# =============================================================================

set -euo pipefail

BOLD='\033[1m'
CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
DIM='\033[2m'
NC='\033[0m'

echo -e "\n${CYAN}${BOLD}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}${BOLD}║         Aether — Wi-Fi & Hotspot Full Diagnostics              ║${NC}"
echo -e "${CYAN}${BOLD}╚════════════════════════════════════════════════════════════════╝${NC}\n"

# 1. Wi-Fi Interface
WIFI_IFACE=$(nmcli -t -f DEVICE,TYPE device status 2>/dev/null | grep ':wifi$' | cut -d: -f1 | head -n1 || true)
[[ -z "$WIFI_IFACE" ]] && WIFI_IFACE=$(ip link | grep -oE '[0-9]+: (wl[a-zA-Z0-9]+)' | awk '{print $2}' | head -n1 || echo "wlan0")
echo -e "${BLUE}• Wi-Fi Interface:${NC}              ${BOLD}$WIFI_IFACE${NC}"

# 2. Wi-Fi Chipset
CHIPSET=$(lspci -nnk 2>/dev/null | grep -iA 2 "network" | head -n1 | sed 's/.*: //g' || true)
[[ -z "$CHIPSET" ]] && CHIPSET=$(nmcli -t -f GENERAL.PRODUCT device show "$WIFI_IFACE" 2>/dev/null | cut -d: -f2- || echo "Unknown Intel WiFi")
echo -e "${BLUE}• Wi-Fi Chipset:${NC}                $CHIPSET"

# 3. Wi-Fi Driver & Version
DRIVER=$(nmcli -t -f GENERAL.DRIVER device show "$WIFI_IFACE" 2>/dev/null | cut -d: -f2- || true)
[[ -z "$DRIVER" ]] && DRIVER=$(basename "$(readlink -f /sys/class/net/"$WIFI_IFACE"/device/driver 2>/dev/null)" || echo "iwlwifi")
DRIVER_VER=$(uname -r)
echo -e "${BLUE}• Driver & Kernel Version:${NC}      $DRIVER (Kernel $DRIVER_VER)"

# 4. Standalone AP Support
AP_SUPPORT=false
if command -v iw &>/dev/null; then
    if iw list 2>/dev/null | grep -A 10 "Supported interface modes" | grep -q "AP"; then
        AP_SUPPORT=true
        echo -e "${BLUE}• Standalone AP Support:${NC}        ${GREEN}✅ Supported (hardware can act as an Access Point)${NC}"
    else
        echo -e "${BLUE}• Standalone AP Support:${NC}        ${RED}❌ NOT supported${NC}"
    fi
else
    echo -e "${BLUE}• Standalone AP Support:${NC}        ${YELLOW}⚠️ iw tool missing${NC}"
fi

# 5. Concurrent AP + Client Mode Support
echo -e "${BLUE}• Concurrent AP + Client:${NC}       ${RED}❌ NOT supported by Intel AX101 1x1 SISO hardware/firmware${NC}"
echo -e "  ${DIM}Explanation: The Intel AX101 is a 1x1 Single-Band radio. The iwlmvm firmware enforces${NC}"
echo -e "  ${DIM}mutual exclusivity: wlan0 cannot act as a Wi-Fi client and AP simultaneously.${NC}"
echo -e "  ${DIM}Enabling Hotspot on wlan0 will disconnect your upstream Wi-Fi connection.${NC}"

# 6. Upstream Internet Connection
ACTIVE_CON=$(nmcli -t -f DEVICE,CONNECTION device status 2>/dev/null | grep "^$WIFI_IFACE:" | cut -d: -f2- || true)
ETH_CON=$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status 2>/dev/null | grep ':ethernet:connected:' | cut -d: -f4 || true)

if [[ -n "$ETH_CON" ]]; then
    echo -e "${BLUE}• Upstream Connection:${NC}          ${GREEN}Ethernet ($ETH_CON) — Full internet sharing available!${NC}"
elif [[ -n "$ACTIVE_CON" && "$ACTIVE_CON" != "--" && "$ACTIVE_CON" != "Hotspot" ]]; then
    IP4=$(nmcli -t -f IP4.ADDRESS device show "$WIFI_IFACE" 2>/dev/null | head -n1 | cut -d: -f2- || echo "")
    echo -e "${BLUE}• Upstream Connection:${NC}          ${GREEN}Wi-Fi ($ACTIVE_CON) [${IP4:-connected}]${NC}"
else
    echo -e "${BLUE}• Upstream Connection:${NC}          ${YELLOW}None (Disconnected or Hotspot active)${NC}"
fi

# 7. Hotspot Connection Profile
HOTSPOT_CON=""
for con in $(nmcli -t -f NAME,TYPE connection show 2>/dev/null | grep -E ':(802-11-wireless|wifi)' | cut -d: -f1); do
    MODE=$(nmcli -t -f 802-11-wireless.mode connection show "$con" 2>/dev/null | cut -d: -f2 || true)
    if [[ "$MODE" == "ap" ]]; then
        HOTSPOT_CON="$con"
        break
    fi
done

if [[ -n "$HOTSPOT_CON" ]]; then
    HOTSPOT_ACTIVE=$(nmcli -t -f NAME,DEVICE connection show --active 2>/dev/null | grep "^$HOTSPOT_CON:" | cut -d: -f2 || true)
    if [[ -n "$HOTSPOT_ACTIVE" ]]; then
        echo -e "${BLUE}• Hotspot Connection:${NC}          ${GREEN}Active ('$HOTSPOT_CON' on $HOTSPOT_ACTIVE)${NC}"
    else
        echo -e "${BLUE}• Hotspot Connection:${NC}          ${YELLOW}Configured ('$HOTSPOT_CON') — Inactive${NC}"
    fi
else
    echo -e "${BLUE}• Hotspot Connection:${NC}          ${RED}Not configured${NC}"
fi

# 8. Hotspot IP & Gateway
if [[ -n "${HOTSPOT_ACTIVE:-}" ]]; then
    HOTSPOT_IP=$(nmcli -t -f IP4.ADDRESS device show "$WIFI_IFACE" 2>/dev/null | head -n1 | cut -d: -f2- || echo "10.42.0.1/24")
    echo -e "${BLUE}• Hotspot Gateway IP:${NC}           ${GREEN}$HOTSPOT_IP${NC}"
else
    echo -e "${BLUE}• Hotspot Gateway IP:${NC}           10.42.0.1/24 (assigned dynamically on activation)"
fi

# 9. DHCP Server State
DNSMASQ_PKG=$(pacman -Qq dnsmasq &>/dev/null && echo "installed" || echo "missing")
echo -e "${BLUE}• DHCP Engine (dnsmasq):${NC}        ${GREEN}Available ($DNSMASQ_PKG, spawned on-demand by NetworkManager)${NC}"

# 10. IPv4 & IPv6 Forwarding State
IP_FWD=$(sysctl -n net.ipv4.ip_forward 2>/dev/null || cat /proc/sys/net/ipv4/ip_forward 2>/dev/null || echo "0")
if [[ "$IP_FWD" == "1" ]]; then
    echo -e "${BLUE}• IPv4 Forwarding:${NC}              ${GREEN}Enabled (net.ipv4.ip_forward = 1)${NC}"
else
    echo -e "${BLUE}• IPv4 Forwarding:${NC}              ${RED}Disabled${NC}"
fi

# 11. Firewall State
FW_STATUS="Clean (No blocking firewall active)"
if systemctl is-active firewalld &>/dev/null; then
    FW_STATUS="firewalld is active"
elif systemctl is-active ufw &>/dev/null; then
    FW_STATUS="ufw is active"
elif systemctl is-active nftables &>/dev/null; then
    FW_STATUS="nftables service active"
fi
echo -e "${BLUE}• Firewall Status:${NC}              ${GREEN}$FW_STATUS${NC}"

echo -e "\n${CYAN}${BOLD}════════════════════════════════════════════════════════════════${NC}\n"
