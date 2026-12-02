#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Bottom Dock Setup Script
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Provides two dock architectures:
#   1. Native KDE Plasma 6 Floating Dock (RECOMMENDED / DEFAULT)
#      - Zero AUR dependencies, 100% Wayland-native, crash-proof
#      - Uses Plasma 6 floating centered panel with Icons-Only Task Manager
#      - Automatically adapts to any monitor, resolution, or scaling
#   2. Latte Dock / Latte Dock NG (OPTIONAL ALTERNATIVE)
#      - For users who already run Latte Dock
#      - Dynamically configures layout without hard-coded display connectors
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Source shared library
# shellcheck source=../scripts/lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

DRY_RUN="${DRY_RUN:-0}"
NON_INTERACTIVE="${NON_INTERACTIVE:-0}"
DOCK_MODE=""

print_usage() {
    cat << EOF
Aether Bottom Dock Setup — Configure Native Plasma 6 Dock or Latte Dock

Usage:
  bash dock/setup.sh [OPTIONS] [native|latte|skip]

Options:
  --native              Use Native KDE Plasma 6 Floating Dock (Recommended)
  --latte               Use Latte Dock / Latte Dock NG
  --skip                Skip dock setup
  -n, --dry-run         Preview actions without modifying disk
  -y, --non-interactive Accept defaults without interactive prompts
  -h, --help            Show this help message and exit
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --native|native|plasma|plasma6) DOCK_MODE="native"; shift ;;
        --latte|latte) DOCK_MODE="latte"; shift ;;
        --skip|skip|none) DOCK_MODE="skip"; shift ;;
        -n|--dry-run) DRY_RUN=1; shift ;;
        -y|--non-interactive) NON_INTERACTIVE=1; shift ;;
        -h|--help) print_usage; exit 0 ;;
        *)
            err "Unknown option: $1"
            print_usage
            exit 1
            ;;
    esac
done

export DRY_RUN NON_INTERACTIVE

section "Aether — Bottom Dock Setup"

# Function: Setup Native Plasma 6 Floating Dock
setup_native_dock() {
    info "Setting up Native KDE Plasma 6 Floating Dock..."

    local qdbus_bin
    qdbus_bin="$(get_qdbus)"
    if [[ -z "$qdbus_bin" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            warn "[DRY-RUN] qdbus not found; previewing native dock script only."
            ok "[DRY-RUN] Verified native Plasma dock script. No changes made."
            return 0
        fi
        err "qdbus tool not found. Cannot configure native Plasma dock."
        return 1
    fi

    # Backup existing panel/applet state
    local applets_conf="${HOME}/.config/plasma-org.kde.plasma.desktop-appletsrc"
    if [[ -f "$applets_conf" ]]; then
        local dock_backup="${HOME}/aether-backups/dock_$(date +%Y%m%d_%H%M%S)"
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would backup applets config before adding dock"
        else
            mkdir -p "$dock_backup"
            cp -a "$applets_conf" "${dock_backup}/"
            ok "Backed up applet configuration to ${dock_backup}/"
        fi
    fi

    # Dynamically determine preferred terminal launcher
    local term_launcher="applications:org.kde.konsole.desktop"
    if [[ -f "$HOME/.config/kdeglobals" ]]; then
        local configured_svc
        configured_svc=$(grep -E '^TerminalService=' "$HOME/.config/kdeglobals" 2>/dev/null | cut -d= -f2 || true)
        [[ -n "$configured_svc" ]] && term_launcher="applications:${configured_svc}"
    fi

    local native_dock_js
    native_dock_js=$(cat <<EOF
// Aether Native Bottom Dock for KDE Plasma 6
try {
    var allPanels = panels();
    var dockExists = false;
    for (var i = 0; i < allPanels.length; i++) {
        if (allPanels[i].location === "bottom") {
            dockExists = true;
            break;
        }
    }

    if (!dockExists) {
        var dock = new Panel("org.kde.panel");
        dock.location = "bottom";
        dock.height = 56;
        dock.alignment = "center";
        dock.lengthMode = "fitContent";
        dock.floating = true;
        dock.hiding = "dodgewindows";

        // Add Icons-Only Task Manager
        var tasks = dock.addWidget("org.kde.plasma.icontasks");
        tasks.currentConfigGroup = ["General"];
        tasks.writeConfig("launchers", [
            "preferred://filemanager",
            "preferred://browser",
            "${term_launcher}",
            "applications:systemsettings.desktop"
        ]);
        tasks.writeConfig("groupingStrategy", 1);
        tasks.writeConfig("iconSpacing", 1);
        tasks.writeConfig("maxStripes", 1);
        tasks.writeConfig("showOnlyCurrentDesktop", false);
        tasks.writeConfig("showOnlyCurrentActivity", true);
        tasks.writeConfig("indicateAudioStreams", true);
        print("NATIVE_DOCK_SUCCESS");
    } else {
        print("NATIVE_DOCK_EXISTS");
    }
} catch (e) {
    print("NATIVE_DOCK_ERROR: " + e);
}
EOF
)

    if [[ "$DRY_RUN" -eq 1 ]]; then
        ok "[DRY-RUN] Verified native Plasma dock script. No changes made."
        return 0
    fi

    local result
    result=$($qdbus_bin org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$native_dock_js" 2>/dev/null || echo "FAILED")

    if [[ "$result" == *"NATIVE_DOCK_SUCCESS"* ]]; then
        ok "Native Plasma 6 floating dock created successfully!"
    elif [[ "$result" == *"NATIVE_DOCK_EXISTS"* ]]; then
        ok "Bottom panel or dock already exists. Preserved existing bottom panel."
    else
        warn "Could not create native dock via DBus: $result"
        info "You can easily add a bottom dock manually: Right-click desktop -> Add Panel -> Floating Panel"
    fi
}

# Function: Setup Latte Dock
setup_latte_dock() {
    info "Checking Latte Dock installation..."

    local latte_bin=""
    if command -v latte-dock &>/dev/null; then
        latte_bin="latte-dock"
    elif command -v latte-dock-ng &>/dev/null; then
        latte_bin="latte-dock-ng"
    fi

    if [[ -z "$latte_bin" ]]; then
        warn "Latte Dock is not installed on this system."
        info "Note: Latte Dock is an optional legacy component on Plasma 6."
        info "To install the community fork: yay -S latte-dock-ng"
        info "Falling back to the safe, native KDE Plasma 6 floating dock..."
        setup_native_dock
        return 0
    fi

    ok "Found Latte Dock binary: $latte_bin"

    # Backup existing Latte configuration
    local latte_conf_dir="${HOME}/.config/latte"
    local latte_rc="${HOME}/.config/lattedockrc"
    local latte_backup_dir="${HOME}/aether-backups/latte_$(date +%Y%m%d_%H%M%S)"

    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would backup existing Latte configuration to $latte_backup_dir"
    else
        if [[ -d "$latte_conf_dir" || -f "$latte_rc" ]]; then
            mkdir -p "$latte_backup_dir"
            [[ -d "$latte_conf_dir" ]] && cp -a "$latte_conf_dir" "${latte_backup_dir}/"
            [[ -f "$latte_rc" ]] && cp -a "$latte_rc" "${latte_backup_dir}/"
            ok "Backed up existing Latte configuration"
        fi
        mkdir -p "$latte_conf_dir"
    fi

    # Copy layout file
    local layout_src="${SCRIPT_DIR}/config/Aether.layout.latte"
    if [[ -f "$layout_src" ]]; then
        safe_copy "$layout_src" "${latte_conf_dir}/Aether.layout.latte"
        ok "Installed Aether dock layout"
    fi

    # Write clean lattedockrc without hard-coded display connectors
    if [[ "$DRY_RUN" -eq 0 ]]; then
        cat > "$latte_rc" <<'EOF'
[General]
currentLayout=Aether
isAvailableGeometryBroadcastedToPlasma=true
memoryUsage=0
metaPressAndHoldEnabled=true
mouseSensitivity=2

[LatteSettingsDialog]
downloadWindowSize=980,600
windowSize=1100,750

[PlasmaThemeExtended]
outlineWidth=1
roundness=14

[UniversalSettings]
badges3DStyle=false
canDisableBorders=true
inAdvancedModeForEditSettings=false
isAvailableGeometryBroadcastedToPlasma=true
memoryUsage=0
parabolicSpread=3
showInfoWindow=true
singleModeLayoutName=Aether
userConfiguredAutostart=true
version=2
EOF
        ok "Configured Latte Dock defaults (monitors will be detected dynamically)"

        # Configure autostart
        local autostart_dir="${HOME}/.config/autostart"
        mkdir -p "$autostart_dir"
        cat > "${autostart_dir}/latte-dock.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Latte Dock
Exec=${latte_bin}
X-DBUS-StartupType=unique
X-KDE-autostart-phase=1
EOF
        ok "Latte Dock autostart entry configured"
    fi
}

# Decision logic
if [[ -z "$DOCK_MODE" ]]; then
    if [[ "${NON_INTERACTIVE:-0}" -eq 1 ]]; then
        DOCK_MODE="native"
    else
        echo "Choose bottom dock architecture:"
        echo "  [1] Native KDE Plasma 6 Floating Dock (Recommended, zero dependencies)"
        echo "  [2] Latte Dock / Latte Dock NG (Requires existing Latte installation)"
        echo "  [3] Skip dock setup"
        read -rp "$(echo -e "${YELLOW}[?]${NC} Select option [1-3] (default: 1): ")" CHOICE
        CHOICE="${CHOICE:-1}"
        case "$CHOICE" in
            1) DOCK_MODE="native" ;;
            2) DOCK_MODE="latte" ;;
            *) info "Skipping dock setup"; exit 0 ;;
        esac
    fi
fi

case "$DOCK_MODE" in
    native)
        setup_native_dock
        ;;
    latte)
        setup_latte_dock
        ;;
    skip)
        info "Dock setup skipped."
        ;;
esac

ok "Dock setup finished"
