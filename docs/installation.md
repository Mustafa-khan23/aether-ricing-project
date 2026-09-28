# Aether — Installation Guide

## Prerequisites

- **Arch Linux** (fresh or existing installation)
- **KDE Plasma 6** (`plasma-meta` or `plasma-desktop`)
- **SDDM** as display manager
- An AUR helper (`yay` or `paru`)
- Internet connection (for package installation)

## Quick Install

```bash
cd ~/My-ArchScripts
./backup.sh          # Always backup first
./install.sh         # Interactive installer
```

## Step-by-Step Install

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/My-ArchScripts.git ~/My-ArchScripts
cd ~/My-ArchScripts
```

### 2. Make scripts executable

```bash
chmod +x install.sh uninstall.sh backup.sh restore.sh update.sh
chmod +x panel/setup.sh dock/setup.sh sddm/install.sh
chmod +x scripts/theme/set-wallpaper.sh
chmod +x scripts/utilities/reset-component.sh
```

### 3. Run the backup

```bash
./backup.sh
```

This creates a timestamped backup in `~/aether-backups/`.

### 4. Run the installer

```bash
./install.sh
```

The installer will:
- Check your system compatibility
- Show exactly what will be changed
- Ask for confirmation before each major step
- Install required packages
- Apply all configurations
- Offer optional SDDM installation (root required)

### 5. Add wallpapers

Place wallpaper images in:
- `wallpapers/desktop/` — Main desktop
- `wallpapers/lockscreen/` — Lock screen
- `wallpapers/sddm/` — Login screen

Apply desktop wallpaper:
```bash
bash scripts/theme/set-wallpaper.sh wallpapers/desktop/your-image.jpg
```

### 6. Log out and back in

Some changes (especially fonts and cursor) require a re-login.

## Manual Installation (Component by Component)

### Color Scheme Only
```bash
cp kde/colors/AetherDark.colors ~/.local/share/color-schemes/
plasma-apply-colorscheme AetherDark
```

### Panel Only
```bash
bash panel/setup.sh
```

### Dock Only
```bash
bash dock/setup.sh
latte-dock &
```

### Terminal Only
```bash
cp terminal/konsole/AetherDark.colorscheme ~/.local/share/konsole/
cp terminal/konsole/Aether.profile ~/.local/share/konsole/
```

### SDDM Only
```bash
sudo bash sddm/install.sh
```

### Fastfetch Only
```bash
cp shell/fastfetch/config.jsonc ~/.config/fastfetch/
fastfetch
```

## Post-Installation

1. **Fine-tune the dock**: Right-click the dock → "Edit Dock" → adjust icon size, magnification, spacing
2. **Set wallpaper**: Place images and use the wallpaper script
3. **Configure P10k colors**: If you want P10k to match Aether more closely, run `p10k configure`
4. **Review virtual desktops**: Settings → Virtual Desktops (4 are configured by default)
5. **Test fastfetch**: Open a new terminal and run `fastfetch`

## Updating

After pulling new changes:
```bash
./update.sh
```

## Uninstalling

```bash
./uninstall.sh
```

This removes Aether-specific files and offers to restore from backup.
