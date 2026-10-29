# Aether Ricing Project — Repository Safety Audit & Refactoring Report

**Date**: 2026-10-30  
**Repository**: ArchLinux-Ricing-Scripts (Desktop Theme: Aether)  
**Target Environment**: Arch Linux + KDE Plasma 6  
**Auditor**: Senior Linux Desktop Engineer & Arch Linux Reviewer  

---

## Executive Summary

A comprehensive, line-by-line audit of all scripts, configuration files, QML files, and documentation was conducted. The repository contains solid core aesthetics (the `AetherDark` color palette, typography guidelines, and Konsole themes are well-designed), but suffers from **critical safety hazards**, **invasive system modifications**, **hard-coded personal hardware/paths**, and **duplicated/conflicting components**.

Most severely, the desktop configuration previously suffered from missing KDE panels and dock crashes because:
1. `panel/setup.sh` systematically executes `while (panels().length > 0) { panels()[0].remove(); }` without backing up applet state or verifying widget creation success.
2. `dock/setup.sh` writes a hard-coded display connector (`10=eDP-1:::0,0 1600x900`) and hard-coded application launchers into `~/.config/lattedockrc`, while referencing an uninstalled and unmaintained AUR package (`latte-dock-ng`).
3. SDDM configurations clobber system-wide `/etc/sddm.conf` and delete drop-ins from `/etc/sddm.conf.d/`.
4. Lock screen installers overwrite official package files in `/usr/share/plasma/shells/org.kde.plasma.desktop/`.
5. Multiple scripts contain personal user paths (`/home/mustafa-kde/`), personal avatars, and personal Wi-Fi hardware workarounds.

---

## Detailed Findings by Component

### 1. Panel & Plasma Desktop Management (CRITICAL)

- **Affected Files**: `panel/setup.sh`, `scripts/utilities/reset-component.sh`, `docs/troubleshooting.md`, `install.sh`
- **Confirmed Defects**:
  - **Unconditional Panel Destruction**: `panel/setup.sh` lines 38–41:
    ```javascript
    while (panels().length > 0) {
        panels()[0].remove();
    }
    ```
    This destroys every panel on the user's system without backing up `~/.config/plasma-org.kde.plasma.desktop-appletsrc` immediately before execution. If the subsequent `addWidget` calls fail or `plasmashell` terminates, the user is left with no taskbar, no system tray, and no application launcher.
  - **Reset Script Does Not Restore Defaults**: `scripts/utilities/reset-component.sh` implements `reset-component.sh panel` by executing the exact same destructive snippet: removing all panels and leaving the user with zero panels, rather than restoring Plasma's default panel template.
  - **Destructive Troubleshooting Advice**: `docs/troubleshooting.md` recommends `rm -rf ~/.config/plasma-org.kde.plasma.desktop-appletsrc` and `rm -rf ~/.config/plasmashellrc`. This nukes the user's entire desktop setup, applets, and desktop icons.
  - **Unsafe Session Restart Commands**: Multiple files advise `plasmashell --replace &`. In KDE Plasma 6 (which uses systemd user units to supervise desktop components), running `plasmashell --replace` spawns unmanaged processes, triggers race conditions, and frequently freezes the Wayland session. The official Plasma 6 mechanism is `systemctl --user restart plasma-plasmashell.service` or `kquitapp6 plasmashell && kstart6 plasmashell`.
- **Planned Fix**:
  - Back up `plasma-org.kde.plasma.desktop-appletsrc` before any panel operation.
  - Guard panel replacement: prompt the user, inspect existing panels, and provide a verified fallback to restore the default KDE panel layout (`loadTemplate("org.kde.plasma.desktop.defaultPanel")`) if creation fails.
  - Fix `reset-component.sh panel` to restore KDE's standard default panel.
  - Remove all advice recommending `rm -rf` on Plasma applet configuration.

---

### 2. Dock Architecture & Latte Dock Hazards (CRITICAL)

- **Affected Files**: `dock/setup.sh`, `dock/config/Aether.layout.latte`, `dock/README.md`, `packages/aur-packages.txt`, `install.sh`
- **Confirmed Defects**:
  - **Hard-Coded Display Connector & Resolution**: `dock/setup.sh` lines 75–76:
    ```ini
    [ScreenConnectors]
    10=eDP-1:::0,0 1600x900
    ```
    This overwrites the user's `~/.config/lattedockrc` with the author's screen connector (`eDP-1`) and resolution (`1600x900`). Any user with an external monitor, a different connector (e.g. `DP-1`, `HDMI-A-1`), or a different resolution will experience dock positioning bugs, misplaced docks, or complete dock invisibility.
  - **Hard-Coded Application Launchers**: Lines 85 hard-code `google-chrome.desktop`, `code.desktop`, `Alacritty.desktop`, and `org.telegram.desktop.desktop`. If these applications are not installed, the dock displays broken launcher placeholders.
  - **Unresolved AUR Dependency & Script Abortion**: `packages/aur-packages.txt` comments out `latte-dock-ng`, but `dock/setup.sh` checks for `latte-dock-ng` and exits with code 1 (`exit 1`) if it is not found. Under `set -e`, running `install.sh` aborts prematurely when dock setup is selected on a clean system!
  - **Latte Dock Compatibility on Plasma 6**: Latte Dock was officially abandoned by its upstream author during Plasma 5. While community forks (`latte-dock-ng`) exist on the AUR, they frequently fail to build or crash under Qt 6 updates.
- **Planned Fix**:
  - Introduce **Native KDE Plasma 6 Bottom Dock** support as the primary, zero-AUR dock mechanism. Plasma 6 natively supports floating, centered panels with icons-only task managers, dodge-windows visibility, and blur without requiring external unmaintained packages.
  - Make Latte Dock an optional alternative for users who already have it, without hard-coding display connectors (dynamically determine screen connectors or omit the section to let Latte auto-detect).
  - Check for launcher desktop files before pinning them, falling back to standard KDE applications (Dolphin, default browser, Konsole/terminal, System Settings).

---

### 3. SDDM Login Screen & Theme Duplication (HIGH)

- **Affected Files**: `sddm/`, `sddm-glassmorphism/`, `sddm-backup/`
- **Confirmed Defects**:
  - **Three Conflicting Directories**:
    1. `sddm/theme/aether/`: A clean, native Aether SDDM theme with QML and `theme.conf`.
    2. `sddm-glassmorphism/`: A modified version of third-party "Pixie" SDDM theme by xCaptaiN09, containing personal avatar photos and personal hardcoded paths.
    3. `sddm-backup/`: Contains committed machine backups (`backup_20261002_221340`, `backup_20261002_222509`), duplicate files, and upstream copies.
  - **Destructive System Configuration Overwrites**:
    `sddm-glassmorphism/install.sh` and `sddm-glassmorphism/fix-conflicts.sh` completely overwrite `/etc/sddm.conf` with a single block, wiping all other user settings (such as autologin, NumLock, Wayland/X11 greeter settings), and delete configuration files in `/etc/sddm.conf.d/`.
  - **Personal User Information & Paths**:
    - `sddm-glassmorphism/fix-conflicts.sh` contains: `BACKUP_DIR="/home/mustafa-kde/My-ArchScripts/sddm-backup/..."` and `chown -R mustafa-kde:mustafa-kde`.
    - `sddm-glassmorphism/restore.sh` contains: `FALLBACK_BACKUP="/home/mustafa-kde/..."`.
    - `sddm-glassmorphism/assets/avatar.jpg` contains the author's personal avatar image.
- **Planned Fix**:
  - Establish `sddm/theme/aether/` as the single canonical SDDM theme for Aether. It is self-contained, matches the Aether design specification, and requires no external asset hacks.
  - Remove personal paths, personal avatars, and stale machine backup directories from the public repository.
  - Preserve third-party license and attribution files where required.
  - Implement non-destructive drop-in configuration using `/etc/sddm.conf.d/10-aether-theme.conf` without touching `/etc/sddm.conf` directly.
  - SDDM installation remains strictly opt-in with explicit root warnings, backup of existing theme settings, and a working restore command.

---

### 4. Lockscreen System File Overwrite (HIGH)

- **Affected Files**: `lockscreen-glassmorphism/install.sh`, `lockscreen-glassmorphism/*.qml`
- **Confirmed Defects**:
  - `lockscreen-glassmorphism/install.sh` writes directly to `/usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/`, overwriting files owned by the official Arch package `plasma-desktop`.
  - On the next `pacman -Syu` that updates `plasma-desktop`, pacman will either fail with file conflict errors or overwrite the customizations, potentially breaking lock screen authentication.
  - `kde/lockscreen/kscreenlockerrc` hard-codes:
    `Image=file:///home/mustafa-kde/My-ArchScripts/wallpapers/lockscreen/default.jpg`
- **Planned Fix**:
  - Document that system lockscreen modification is unsafe for a public dotfiles repository.
  - Configure lockscreen safely at user-level via `kwriteconfig6` in `~/.config/kscreenlockerrc` (wallpaper, timeout, lock grace), pointing to portable `$HOME` wallpaper paths.
  - Archive or safely modularize any QML lockscreen enhancements as experimental/advanced only, with explicit restoration procedures.

---

### 5. Personal Identifiers, Machine-Specific DPI & Hardware Scripts (HIGH)

- **Affected Files**: `kde/lockscreen/kscreenlockerrc`, `gtk/settings/gtk*.ini`, `kde/kwin/kwinrc`, `shell/zsh/aether.zsh`, `scripts/system/hotspot-*`, `config/applications/kcm_mobile_hotspot.desktop`
- **Confirmed Defects**:
  - **Hard-Coded Home Directory**: References to `/home/mustafa-kde/` and `~/My-ArchScripts` throughout zshrc aliases, installer paths, and config files.
  - **Screen DPI & Fractional Scaling**: `gtk3-settings.ini` and `gtk4-settings.ini` hard-code `gtk-xft-dpi=117964` (1.2x scale), and `kde/kwin/kwinrc` hard-codes `[Xwayland] Scale=1.2`. If applied to other machines, this forces incorrect scaling on standard 96 DPI displays or 4K monitors.
  - **Personal Wi-Fi Hotspot Utility**: `scripts/system/hotspot-*.sh` and `kcm_mobile_hotspot.desktop` are custom networking workarounds for the author's specific "Intel AX101 Wi-Fi card" to share ethernet over Wi-Fi. They modify NetworkManager connections and firewall rules, which violates the requirement to never alter networking or critical system services in a desktop rice.
- **Planned Fix**:
  - Replace all personal paths with dynamic, portable paths (`$HOME`, `$SCRIPT_DIR`, or standard XDG paths).
  - Remove hard-coded DPI (`gtk-xft-dpi`) and Xwayland scaling from static GTK/KWin configuration templates so the user's display manager handles DPI naturally.
  - Remove personal hotspot scripts from the rice installer; isolate or remove them from public repository scope.

---

### 6. Desktop Clock & Universal Accessibility (VERIFIED)

- **Affected Files**: `panel/setup.sh`, `sddm/theme/aether/Main.qml`, `lockscreen-glassmorphism/GlassClock.qml`
- **Confirmed Status**:
  - All existing clock implementations were audited.
  - No prayer times (Namaz, Salah, Azan), Islamic schedule calculations, or religious integrations exist in the code.
  - The digital clock displays standard system time and date formatted via `Qt.locale()`.
- **Planned Improvement**:
  - Ensure the top panel digital clock is cleanly configured to use standard locale formatting, 24h or 12h according to system preferences, with no location hard-coding.

---

### 7. Shell Scripting Quality & Idempotency (MEDIUM)

- **Affected Files**: `install.sh`, `backup.sh`, `restore.sh`, `uninstall.sh`, `update.sh`, `fonts/install.sh`
- **Confirmed Defects**:
  - `backup.sh` and `restore.sh` parse `ls` output for array population (`BACKUPS=($(ls -1 ...))`), which breaks on filenames with spaces or special characters.
  - `backup.sh` fails to ensure destination directories exist before copying (`cp -a /etc/sddm.conf.d/.`).
  - `install.sh` suppresses pacman output with `2>/dev/null`, making troubleshooting failed package downloads impossible.
  - `install.sh` duplicates code from `fonts/install.sh` and `gtk/`.
  - Inconsistent font package naming: `inter-font` vs `ttf-inter`.
- **Planned Fix**:
  - Use `nullglob` and safe array expansion instead of parsing `ls`.
  - Ensure directory existence prior to any `cp` invocation.
  - Show pacman/AUR helper installation steps clearly and log failures.
  - Deduplicate installation logic: call modular component functions or standalone scripts consistently.
  - Provide dry-run (`--dry-run` or `-n`) mode in `install.sh` and `restore.sh`.

---

## Remediation Roadmap

| Step | Action | Priority |
|---|---|---|
| **1. Repository Cleanup** | Archive/remove stale personal backups (`sddm-backup/`), personal avatar, and unneeded hardware scripts (`hotspot-*`). | High |
| **2. Core Engine Architecture** | Implement `scripts/lib/utils.sh` for unified logging, backup, validation, and XDG path resolution. | High |
| **3. Safety-First Backup/Restore** | Overhaul `backup.sh` and `restore.sh` with component-level selection, dry-run, and atomic writes. | Critical |
| **4. Panel Safeguards** | Rewrite `panel/setup.sh` to back up applets first, prompt before modifying panels, and provide KDE default fallback. | Critical |
| **5. Native Plasma 6 Dock** | Refactor `dock/setup.sh` to support a native KDE Plasma 6 floating bottom dock with zero AUR requirements; clean Latte layout. | Critical |
| **6. SDDM Theme Standardization** | Standardize on `sddm/theme/aether/` as the single canonical SDDM theme with safe drop-in `/etc/sddm.conf.d/`. | High |
| **7. Personal Identifiers Removal** | Clean all paths, DPI overrides, and usernames across all files. | High |
| **8. Static Verification** | Run `bash -n` on all scripts, check QML syntax, and verify zero regressions. | High |
| **9. Documentation Rewrite** | Update `README.md`, `installation.md`, `architecture.md`, `troubleshooting.md`. | High |

---
