# Aether Ricing Project — Troubleshooting & Recovery Guide

This guide provides safe, verified diagnostic and recovery steps for common KDE Plasma 6 desktop scenarios.

---

## 1. Top Panel or Dock Issues

### Missing Top Panel
If your top panel disappears or fails to create:
1. **Restore default KDE panel layout immediately**:
   ```bash
   bash scripts/utilities/reset-component.sh panel
   ```
   Or evaluate via DBus directly:
   ```bash
   qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'loadTemplate("org.kde.plasma.desktop.defaultPanel")'
   ```
2. **Or restore from your Aether backup**:
   ```bash
   bash restore.sh
   # Choose [2] KDE Plasma & Panels only
   ```

### Restarting the Plasma Shell Safely
In KDE Plasma 6, desktop components are supervised by systemd. **Never run `plasmashell --replace`**, which creates orphaned unmanaged processes and freezes Wayland sessions.

Use the official systemd user unit command:
```bash
systemctl --user restart plasma-plasmashell.service
```

---

## 2. Appearance & Color Issues

### Colors Don't Immediately Update
KDE Plasma caches color schemes. If colors do not update immediately:
```bash
# Re-apply via Plasma CLI
plasma-apply-colorscheme BreezeDark  # temporary reset
plasma-apply-colorscheme AetherDark  # apply Aether

# Or reload KWin compositor
qdbus6 org.kde.KWin /KWin reconfigure
```

### Fonts Not Displaying Properly
If Inter or JetBrains Mono fonts appear substituted:
1. Verify package installation:
   ```bash
   pacman -Q inter-font ttf-jetbrains-mono-nerd
   ```
2. Refresh the fontconfig cache:
   ```bash
   fc-cache -fv
   ```
3. Re-run font setup:
   ```bash
   bash fonts/install.sh
   ```

---

## 3. SDDM Login Issues

### Login Screen Theme Doesn't Appear
1. Check that the drop-in override exists:
   ```bash
   cat /etc/sddm.conf.d/10-aether-theme.conf
   ```
   Expected output:
   ```ini
   [Theme]
   Current=aether
   ```
2. Preview the theme directly in test mode:
   ```bash
   # Modern Qt6 SDDM:
   sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/aether

   # Qt5 SDDM:
   sddm-greeter --test-mode --theme /usr/share/sddm/themes/aether
   ```

### Reverting SDDM Theme
To revert to your previous SDDM theme at any time:
```bash
sudo rm /etc/sddm.conf.d/10-aether-theme.conf
```
Your underlying `/etc/sddm.conf` and all other system settings remain completely intact.

---

## 4. Dock Customization & Recovery

### Native Plasma 6 Dock
- To edit, resize, or add widgets: Right-click the bottom dock → click **Show Panel Configuration**.
- To change autohide behavior: In the panel configuration bar, change **Visibility** to *Always Visible*, *Auto Hide*, or *Dodge Windows*.

### Latte Dock (Optional Alternative)
If you opted for Latte Dock and it does not start:
1. Verify package:
   ```bash
   pacman -Q latte-dock-ng 2>/dev/null || pacman -Q latte-dock
   ```
2. Test start from terminal to observe output:
   ```bash
   latte-dock
   ```
3. If Latte crashes under newer Qt6 libraries, switch to Aether's native dock:
   ```bash
   bash dock/setup.sh native
   ```

---

## 5. Safe Desktop Recovery Options

### Revert All Aether Customizations
```bash
bash uninstall.sh
```

### Granular Component Reset
```bash
bash scripts/utilities/reset-component.sh <component>
```
Supported components: `colors`, `fonts`, `icons`, `cursor`, `panel`, `dock`, `kwin`, `konsole`, `fastfetch`, `gtk`.

### Interactive Backup Restoration
```bash
bash restore.sh
```
Lets you pick any timestamped backup from `~/aether-backups/` and restore either all files or a specific component.
