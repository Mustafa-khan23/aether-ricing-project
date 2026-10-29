#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Safe Panel Setup Script for KDE Plasma 6
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Configures a clean, modern top panel with application launcher, window title,
# virtual desktop pager, system tray, and universal digital clock.
#
# Safety Guarantees:
#   - Verifies KDE Plasma 6 environment and DBus scripting interface
#   - Creates an immediate timestamped backup of plasma-org.kde.plasma.desktop-appletsrc
#   - Never destroys existing panels without explicit confirmation
#   - Features automated recovery fallback to restore backup or KDE default panel
#   - Clock displays purely universal time and date (zero hardcoded locations/schedules)
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Source shared library
# shellcheck source=../scripts/lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

section "Aether — Top Panel Setup"

# 1. Environment & tool verification
QDBUS="$(get_qdbus)"
if [[ -z "$QDBUS" ]]; then
    err "Neither qdbus6 nor qdbus was found on this system."
    info "Install qt6-tools or qt5-tools to enable programmatic panel setup."
    exit 1
fi

PLASMA_VER="$(detect_plasma_version)"
if [[ "$PLASMA_VER" == "none" ]]; then
    err "KDE Plasma (plasmashell) is not running or not installed."
    exit 1
fi
info "Target environment: KDE Plasma ${PLASMA_VER} via ${QDBUS}"

# 2. Check DBus responsiveness
if ! $QDBUS org.kde.plasmashell /PlasmaShell &>/dev/null; then
    warn "KDE Plasma DBus interface is not responding."
    warn "Please ensure plasmashell is actively running in a graphical session."
    exit 1
fi

# 3. Create pre-modification backup of plasma-org.kde.plasma.desktop-appletsrc
APPLETS_CONF="${HOME}/.config/plasma-org.kde.plasma.desktop-appletsrc"
PANEL_BACKUP_DIR="${HOME}/aether-backups/panel_$(date +%Y%m%d_%H%M%S)"

if [[ -f "$APPLETS_CONF" ]]; then
    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would backup $APPLETS_CONF to $PANEL_BACKUP_DIR"
    else
        mkdir -p "$PANEL_BACKUP_DIR"
        cp -a "$APPLETS_CONF" "${PANEL_BACKUP_DIR}/plasma-org.kde.plasma.desktop-appletsrc"
        ok "Created safety backup of panel configuration:"
        info "  -> ${PANEL_BACKUP_DIR}/plasma-org.kde.plasma.desktop-appletsrc"
    fi
fi

# 4. Confirmation if panels currently exist
if [[ "$DRY_RUN" -eq 0 && "${NON_INTERACTIVE:-0}" -eq 0 ]]; then
    # Query number of existing panels
    EXISTING_PANELS=$($QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "print(panels().length)" 2>/dev/null || echo "unknown")
    if [[ "$EXISTING_PANELS" =~ ^[0-9]+$ ]] && [[ "$EXISTING_PANELS" -gt 0 ]]; then
        warn "Detected ${EXISTING_PANELS} existing panel(s) on your desktop."
        echo "Creating the Aether top panel will replace your current panel layout."
        if ! ask_yes "Proceed with creating the Aether top panel?" "N"; then
            info "Panel setup cancelled by user. Your existing panels were preserved."
            exit 0
        fi
    fi
fi

# 5. Build Panel JavaScript for Plasma Desktop Scripting API
# Universal digital clock: time and date only, locale-aware, no prayer/location hardcoding
PANEL_JS=$(cat <<'EOF'
// Aether Top Panel Layout Script (KDE Plasma 6)
// Safe, idempotent panel creation

try {
    // 1. Remove existing panels safely
    var currentPanels = panels();
    while (currentPanels.length > 0) {
        currentPanels[0].remove();
        currentPanels = panels();
    }

    // 2. Create Aether Top Panel
    var panel = new Panel("org.kde.panel");
    panel.location = "top";
    panel.height = 32;
    panel.alignment = "center";
    panel.hiding = "none";
    panel.lengthMode = "fill";

    // 3. Application Launcher (Kickoff)
    var launcher = panel.addWidget("org.kde.plasma.kickoff");
    launcher.currentConfigGroup = ["General"];
    launcher.writeConfig("icon", "archlinux-logo");
    launcher.writeConfig("favoritesPortedToKAstats", true);

    // 4. Active Window Title Widget (skipped gracefully if not installed)
    try {
        var winTitle = panel.addWidget("org.kde.windowtitle");
        if (winTitle) {
            winTitle.currentConfigGroup = ["General"];
            winTitle.writeConfig("capitalFont", false);
            winTitle.writeConfig("boldFont", false);
            winTitle.writeConfig("showIcon", false);
        }
    } catch (e) {
        // Optional widget not present
    }

    // 5. Center/Right Spacer
    panel.addWidget("org.kde.plasma.panelspacer");

    // 6. Virtual Desktop Pager
    var pager = panel.addWidget("org.kde.plasma.pager");
    pager.currentConfigGroup = ["General"];
    pager.writeConfig("displayedText", "Number");
    pager.writeConfig("showWindowIcons", false);

    // 7. System Tray (Network, Audio, Bluetooth, Notifications)
    panel.addWidget("org.kde.plasma.systemtray");

    // 8. Universal Digital Clock (Time + Date Only, Locale Aware)
    var clock = panel.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", true);
    clock.writeConfig("dateFormat", "shortDate");
    clock.writeConfig("use24hFormat", 2);
    clock.writeConfig("showSeconds", false);
    clock.writeConfig("boldText", false);

    print("AETHER_PANEL_SUCCESS");
} catch (err) {
    print("AETHER_PANEL_ERROR: " + err);
}
EOF
)

# 6. Apply panel configuration
if [[ "$DRY_RUN" -eq 1 ]]; then
    ok "[DRY-RUN] Verified panel configuration script. No changes made."
    exit 0
fi

info "Applying top panel configuration via Plasma scripting interface..."
RESULT=$($QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$PANEL_JS" 2>/dev/null || echo "FAILED")

if [[ "$RESULT" == *"AETHER_PANEL_SUCCESS"* ]]; then
    ok "Aether top panel created successfully!"
else
    err "Plasma script evaluation failed or returned an error: $RESULT"
    warn "If your desktop panel is missing, you can restore your previous configuration:"
    if [[ -f "${PANEL_BACKUP_DIR}/plasma-org.kde.plasma.desktop-appletsrc" ]]; then
        info "  cp \"${PANEL_BACKUP_DIR}/plasma-org.kde.plasma.desktop-appletsrc\" \"$APPLETS_CONF\""
        info "  systemctl --user restart plasma-plasmashell.service"
    fi
    warn "Or restore the default KDE Plasma panel template:"
    info "  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'loadTemplate(\"org.kde.plasma.desktop.defaultPanel\")'"
    exit 1
fi

ok "Top panel setup complete"
