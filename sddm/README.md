# SDDM Theme

The Aether SDDM theme provides a matching login experience.

## ⚠️ Requires Root

SDDM themes are system-wide and require `sudo` to install.

```bash
sudo bash sddm/install.sh
```

## Features

- Clock display (HH:MM + day/date)
- User selector (dropdown)
- Password field with focus animation
- Session selector (Wayland / X11)
- Power buttons: Suspend, Restart, Shutdown
- Dark overlay on wallpaper for readability
- Aether color palette throughout
- Inter font family

## Files

| File | Purpose |
|---|---|
| `theme/aether/Main.qml` | Main QML layout |
| `theme/aether/theme.conf` | Color/layout configuration |
| `theme/aether/metadata.desktop` | Theme metadata |
| `theme/aether/background.jpg` | Login wallpaper (added during install) |
| `install.sh` | Root installer with backup |

## Wallpaper

Place your SDDM wallpaper in `wallpapers/sddm/` before running `install.sh`.
It will be copied to the theme directory automatically.

## Revert

The installer backs up existing SDDM config. To revert:
```bash
# Check backup files
ls /etc/sddm.conf.aether-backup.*

# Restore
sudo cp /etc/sddm.conf.aether-backup.TIMESTAMP /etc/sddm.conf
sudo rm /etc/sddm.conf.d/aether-theme.conf
```
