# Aether Ricing Project — SDDM Theme

The Aether SDDM theme provides a matching deep-space login experience with subtle blur, clean typography, and the Aether color palette.

---

## ⚠️ System-Level Notice & Requirements

SDDM is the system display manager. Theme installation modifies system directories and requires root privileges (`sudo`).

Installation uses the **safe drop-in method** recommended by modern SDDM:
- Theme files are placed in `/usr/share/sddm/themes/aether/`
- Configuration is activated via `/etc/sddm.conf.d/10-aether-theme.conf`
- **Your existing `/etc/sddm.conf` and other drop-in configs are NEVER overwritten or deleted.**

---

## Installation

```bash
sudo bash sddm/install.sh
```

## Preview Without Logging Out

```bash
# For modern SDDM (Qt6):
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/aether

# For legacy SDDM (Qt5):
sddm-greeter --test-mode --theme /usr/share/sddm/themes/aether
```

## Reverting / Uninstallation

To restore your previous SDDM theme, simply remove the drop-in override:

```bash
sudo rm /etc/sddm.conf.d/10-aether-theme.conf
```

To remove the theme files as well:

```bash
sudo rm -rf /usr/share/sddm/themes/aether
```
