#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Set Desktop & Lockscreen Wallpaper Utility
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Sets the KDE Plasma desktop and/or lockscreen wallpaper safely via
# the Plasma Scripting API and kwriteconfig6.
#
# Usage:
#   bash scripts/theme/set-wallpaper.sh [--desktop|--lockscreen|--all] <path-to-image>
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$(dirname "$SCRIPT_DIR")")"

# Source shared library
# shellcheck source=../lib/common.sh
if [[ -f "${PROJECT_DIR}/scripts/lib/common.sh" ]]; then
    source "${PROJECT_DIR}/scripts/lib/common.sh"
fi

TARGET="desktop"
DRY_RUN="${DRY_RUN:-0}"
IMAGE_ARG=""

print_usage() {
    cat << EOF
Aether Wallpaper Setter — Configure KDE Plasma desktop & lockscreen wallpaper

Usage:
  bash scripts/theme/set-wallpaper.sh [OPTIONS] <path-to-wallpaper>

Options:
  --desktop             Set desktop wallpaper only (default)
  --lockscreen          Set KDE lockscreen wallpaper only
  --all                 Set both desktop and lockscreen wallpaper
  -n, --dry-run         Preview actions without modifying configuration
  -h, --help            Show this help message and exit

Examples:
  bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg
  bash scripts/theme/set-wallpaper.sh --lockscreen wallpapers/lockscreen/default.jpg
  bash scripts/theme/set-wallpaper.sh --all wallpapers/desktop/default.jpg
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --desktop) TARGET="desktop"; shift ;;
        --lockscreen) TARGET="lockscreen"; shift ;;
        --all) TARGET="all"; shift ;;
        -n|--dry-run) DRY_RUN=1; shift ;;
        -h|--help) print_usage; exit 0 ;;
        -*)
            err "Unknown option: $1"
            print_usage
            exit 1
            ;;
        *)
            IMAGE_ARG="$1"
            shift
            ;;
    esac
done

export DRY_RUN

if [[ -z "$IMAGE_ARG" ]]; then
    err "Missing wallpaper path."
    print_usage
    exit 1
fi

WALLPAPER="$(realpath "$IMAGE_ARG" 2>/dev/null || echo "$IMAGE_ARG")"

if [[ ! -f "$WALLPAPER" ]]; then
    err "Wallpaper file not found: $WALLPAPER"
    exit 1
fi

set_desktop_wallpaper() {
    info "Setting desktop wallpaper: $(basename "$WALLPAPER")"
    local qdbus_bin
    qdbus_bin="$(get_qdbus)"
    if [[ -z "$qdbus_bin" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would set desktop wallpaper via qdbus to file://${WALLPAPER}"
            return 0
        fi
        warn "qdbus tool not found. Set desktop wallpaper manually in System Settings -> Wallpaper."
        return 1
    fi

    local wp_script
    wp_script=$(cat <<EOF
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://${WALLPAPER}");
}
print("WALLPAPER_SUCCESS");
EOF
)

    if [[ "$DRY_RUN" -eq 1 ]]; then
        info "[DRY-RUN] Would apply desktop wallpaper across all virtual desktops: file://${WALLPAPER}"
        return 0
    fi

    local result
    result=$($qdbus_bin org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$wp_script" 2>/dev/null || echo "FAILED")

    if [[ "$result" == *"WALLPAPER_SUCCESS"* ]]; then
        ok "Desktop wallpaper applied across all virtual desktops!"
    else
        warn "Direct DBus evaluation returned: $result"
        info "You can configure this wallpaper via KDE System Settings -> Wallpaper."
    fi
}

set_lockscreen_wallpaper() {
    info "Setting lockscreen wallpaper: $(basename "$WALLPAPER")"
    local kwrite
    kwrite="$(get_kwriteconfig)"
    if [[ -z "$kwrite" ]]; then
        if [[ "$DRY_RUN" -eq 1 ]]; then
            info "[DRY-RUN] Would set kscreenlockerrc Image to file://${WALLPAPER}"
            return 0
        fi
        warn "kwriteconfig tool not found. Set lockscreen wallpaper manually in System Settings -> Screen Locking."
        return 1
    fi

    run_cmd "$kwrite" --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key Image "file://${WALLPAPER}"
    run_cmd "$kwrite" --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General --key FillMode 2
    ok "Lockscreen wallpaper updated in kscreenlockerrc"
}

case "$TARGET" in
    desktop)
        set_desktop_wallpaper
        ;;
    lockscreen)
        set_lockscreen_wallpaper
        ;;
    all)
        set_desktop_wallpaper
        set_lockscreen_wallpaper
        ;;
esac
