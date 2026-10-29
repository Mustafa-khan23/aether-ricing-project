# Aether Ricing Project — Comprehensive Installation Guide

This guide walks you through installing the **Aether Ricing Project** (created by Mustafa Khan) on Arch Linux with KDE Plasma 6.

---

## Prerequisites

Before beginning the installation, ensure your system meets these requirements:

1. **Operating System**: Arch Linux (or verified derivative)
2. **Desktop Environment**: KDE Plasma 6 (`plasma-meta` or `plasma-desktop`)
3. **Session**: Wayland or X11 graphical session actively running
4. **Network Access**: An active internet connection for official package downloads
5. **AUR Helper (Optional)**: `paru` or `yay` if you want the optional `bibata-cursor-theme-bin` package

---

## 1. Quick Start (Recommended)

Open your terminal and run:

```bash
git clone https://github.com/Mustafa-khan23/ArchLinux-Ricing-Scripts.git
cd ArchLinux-Ricing-Scripts
bash install.sh
```

The installer will:
- Check for Arch Linux and KDE Plasma 6
- Display the installation plan and prompt you to confirm
- Create an automatic backup of your existing desktop settings in `~/aether-backups/`
- Install official packages (fonts, icon theme, fastfetch)
- Apply the `AetherDark` color scheme, typography, and KWin blur effects
- Configure the top panel and native floating bottom dock

---

## 2. Installation Profiles

Aether supports modular installation profiles using the `-p` or `--profile` flag:

### Standard Profile (Default)
```bash
bash install.sh --profile standard
```
Installs all user-level components: appearance, top panel, native floating bottom dock, Konsole terminal profile, Fastfetch summary, and non-destructive shell additions.

### Minimal Profile
```bash
bash install.sh --profile minimal
```
Configures appearance only: `AetherDark` color scheme, Inter/JetBrains fonts, Papirus-Dark icons, and KWin blur effects. **Does not alter your existing panels or dock.**

### Full Profile
```bash
bash install.sh --profile full
```
Standard installation plus GTK consistency settings and the root-level SDDM login screen theme (prompts for `sudo`).

### Custom Profile
```bash
bash install.sh --profile custom
```
Interactively prompts for each component individually, allowing complete control over what is installed.

---

## 3. Safe Dry-Run (Preview Mode)

If you wish to inspect exactly what changes will be made before writing anything to disk, run:

```bash
bash install.sh --dry-run
```

---

## 4. Manual / Standalone Component Setup

Every component can be configured independently:

### Color Scheme Only
```bash
cp kde/colors/AetherDark.colors ~/.local/share/color-schemes/
plasma-apply-colorscheme AetherDark
```

### Typography Only
```bash
bash fonts/install.sh
```

### Top Panel Only
```bash
bash panel/setup.sh
```

### Bottom Dock Only
```bash
# For native KDE Plasma 6 floating dock (recommended, 0 dependencies):
bash dock/setup.sh native

# For Latte Dock (if you have latte-dock installed):
bash dock/setup.sh latte
```

### Terminal Only (Konsole)
```bash
cp terminal/konsole/AetherDark.colorscheme ~/.local/share/konsole/
cp terminal/konsole/Aether.profile ~/.local/share/konsole/
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "Aether.profile"
```

### SDDM Login Theme (Requires Root)
```bash
sudo bash sddm/install.sh
```

### Desktop Wallpaper
```bash
bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg
```

---

## 5. Post-Installation Steps

1. **Log out and log back in** to your session for all fonts, window effects, and themes to refresh cleanly.
2. **Apply Wallpaper**: Set your preferred wallpaper using the provided helper:
   ```bash
   bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg
   ```
3. **Customize Dock**: Right-click the bottom dock to adjust icon size, panel length, or pinned applications.
4. **Review Backups**: Your pre-installation settings are backed up at `~/aether-backups/latest`.
