#!/usr/bin/env bash
# =============================================================================
# Aether — Wi-Fi Hotspot Start Script
# =============================================================================
# Starts the personal Wi-Fi Hotspot via NetworkManager
# Usage:
#   bash scripts/system/hotspot-start.sh [SSID] [PASSWORD]
# =============================================================================

set -euo pipefail

BOLD='\033[1m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info() { echo -e "${BLUE}[HOTSPOT]${NC} $1"; }
ok()   { echo -e "${GREEN}[HOTSPOT]${NC} $1"; }
warn() { echo -e "${YELLOW}[HOTSPOT]${NC} $1"; }
err()  { echo -e "${RED}[HOTSPOT]${NC} $1"; }

# 1. Detect Wi-Fi interface
WIFI_IFACE=$(nmcli -t -f DEVICE,TYPE device status 2>/dev/null | grep ':wifi$' | cut -d: -f1 | head -n1 || true)
if [[ -z "$WIFI_IFACE" ]]; then
    err "No Wi-Fi device found on the system."
    exit 1
fi

# 2. Check AP mode capability
if command -v iw &>/dev/null; then
    if ! iw list 2>/dev/null | grep -A 10 "Supported interface modes" | grep -q "AP"; then
        err "Wi-Fi interface $WIFI_IFACE does not support AP (Access Point) mode."
        exit 1
    fi
fi

# 3. Check upstream internet source
HAS_ETHERNET=$(nmcli -t -f DEVICE,TYPE,STATE device status 2>/dev/null | grep ':ethernet:connected' || true)
HAS_USB=$(nmcli -t -f DEVICE,TYPE,STATE device status 2>/dev/null | grep -E ':(ethernet|generic):connected' | grep -v "$WIFI_IFACE" || true)

ACTIVE_WIFI=$(nmcli -t -f DEVICE,CONNECTION device status 2>/dev/null | grep "^$WIFI_IFACE:" | cut -d: -f2- || true)
if [[ -n "$ACTIVE_WIFI" && "$ACTIVE_WIFI" != "--" && "$ACTIVE_WIFI" != "Hotspot" ]]; then
    echo "$ACTIVE_WIFI" > /tmp/aether-last-wifi-connection
    info "Current Wi-Fi connection '$ACTIVE_WIFI' saved for automatic restore upon stopping."
fi

if [[ -z "$HAS_ETHERNET" && -z "$HAS_USB" ]]; then
    warn "NOTE: No secondary upstream connection (Ethernet or USB tethering) detected."
    warn "The Intel AX101 Wi-Fi card cannot maintain client Wi-Fi and AP mode simultaneously."
    warn "Activating the hotspot will disconnect client Wi-Fi while active."
fi

# 4. Handle SSID & Password arguments safely (never hardcoding real passwords)
HOTSPOT_SSID="${1:-Aether-Hotspot}"
HOTSPOT_PASS="${2:-}"

if [[ -z "$HOTSPOT_PASS" ]]; then
    # Generate or read existing hotspot password safely
    EXISTING_PASS=$(nmcli -s -g 802-11-wireless-security.psk connection show Hotspot 2>/dev/null || true)
    if [[ -n "$EXISTING_PASS" ]]; then
        HOTSPOT_PASS="$EXISTING_PASS"
    else
        HOTSPOT_PASS="aether$(tr -dc 'a-zA-Z0-9' < /dev/urandom 2>/dev/null | head -c 6 || echo '123456')"
    fi
fi

if [[ ${#HOTSPOT_PASS} -lt 8 ]]; then
    err "Hotspot password must be at least 8 characters long for WPA2-PSK."
    exit 1
fi

# 5. Ensure Hotspot profile is configured
if ! nmcli connection show "Hotspot" &>/dev/null; then
    info "Creating 'Hotspot' connection profile in NetworkManager..."
    nmcli connection add type wifi ifname "$WIFI_IFACE" con-name Hotspot autoconnect no ssid "$HOTSPOT_SSID" >/dev/null
    nmcli connection modify Hotspot \
        802-11-wireless.mode ap \
        802-11-wireless.band bg \
        ipv4.method shared \
        ipv6.method shared \
        wifi-sec.key-mgmt wpa-psk \
        wifi-sec.psk "$HOTSPOT_PASS" >/dev/null
else
    nmcli connection modify Hotspot 802-11-wireless.ssid "$HOTSPOT_SSID" wifi-sec.psk "$HOTSPOT_PASS" 2>/dev/null || true
fi

# 6. Activate Hotspot
info "Activating Wi-Fi Hotspot on $WIFI_IFACE..."
if nmcli connection up Hotspot; then
    echo ""
    ok "Wi-Fi Hotspot is now ACTIVE!"
    echo -e "  • ${BOLD}SSID:${NC}      $HOTSPOT_SSID"
    echo -e "  • ${BOLD}Password:${NC}  $HOTSPOT_PASS"
    echo -e "  • ${BOLD}Security:${NC}  WPA2-Personal (PSK)"
    echo -e "  • ${BOLD}Gateway:${NC}   10.42.0.1/24"
    echo ""
    info "To stop the hotspot and reconnect to Wi-Fi, run:"
    info "  bash scripts/system/hotspot-stop.sh"
else
    err "Failed to activate Hotspot. Run 'bash scripts/system/hotspot-status.sh' for diagnostics."
    exit 1
fi
