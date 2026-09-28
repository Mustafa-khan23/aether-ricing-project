#!/usr/bin/env bash
# =============================================================================
# Aether — Wi-Fi Hotspot Stop Script
# =============================================================================
# Stops the Wi-Fi Hotspot and restores standard client Wi-Fi connection
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

info() { echo -e "${BLUE}[HOTSPOT]${NC} $1"; }
ok()   { echo -e "${GREEN}[HOTSPOT]${NC} $1"; }
warn() { echo -e "${YELLOW}[HOTSPOT]${NC} $1"; }

WIFI_IFACE=$(nmcli -t -f DEVICE,TYPE device status | grep ':wifi$' | cut -d: -f1 | head -n1 || true)
[[ -z "$WIFI_IFACE" ]] && WIFI_IFACE="wlan0"

# Check if Hotspot is active
HOTSPOT_ACTIVE=$(nmcli -t -f NAME,DEVICE connection show --active | grep -E '^Hotspot:' | cut -d: -f2 || true)

if [[ -n "$HOTSPOT_ACTIVE" ]]; then
    info "Stopping Wi-Fi Hotspot on $HOTSPOT_ACTIVE..."
    nmcli connection down Hotspot >/dev/null 2>&1 || true
    ok "Hotspot stopped."
else
    info "Hotspot is not currently active."
fi

# Restore previous Wi-Fi connection if available
RECONNECTED=false
if [[ -f /tmp/aether-last-wifi-connection ]]; then
    LAST_CON=$(cat /tmp/aether-last-wifi-connection)
    if [[ -n "$LAST_CON" && "$LAST_CON" != "Hotspot" ]]; then
        info "Reconnecting to previous Wi-Fi network: '$LAST_CON'..."
        if nmcli connection up "$LAST_CON" >/dev/null 2>&1; then
            ok "Reconnected to '$LAST_CON'."
            RECONNECTED=true
        fi
    fi
    rm -f /tmp/aether-last-wifi-connection
fi

if [[ "$RECONNECTED" == false ]]; then
    info "Ensuring Wi-Fi is ready for connections..."
    nmcli device set "$WIFI_IFACE" autoconnect yes 2>/dev/null || true
fi

# Print final status
sleep 1
CURRENT_CON=$(nmcli -t -f DEVICE,CONNECTION device status | grep "^$WIFI_IFACE:" | cut -d: -f2- || true)
if [[ -n "$CURRENT_CON" && "$CURRENT_CON" != "--" ]]; then
    ok "Wi-Fi is connected to: $CURRENT_CON"
else
    warn "Wi-Fi is currently disconnected. Connect via KDE tray applet or 'nmcli device wifi connect'."
fi
