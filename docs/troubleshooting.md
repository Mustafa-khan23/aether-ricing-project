# Aether — Troubleshooting

## Common Issues

### Panel doesn't appear after running setup.sh

**Cause**: The Plasma scripting API may fail silently on some Plasma versions.

**Fix**:
```bash
# Try running the script manually
qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$(cat panel/aether-panel-layout.js)"

# Or restart Plasma shell
plasmashell --replace &>/dev/null & disown
```

If the scripting API doesn't work:
1. Right-click desktop → "Enter Edit Mode"
2. Click "Add Panel" → "Empty Panel"
3. Add widgets manually (launcher, spacer, pager, tray, clock)

---

### Colors don't apply / look wrong

**Cause**: KDE caches color schemes. The cache may be stale.

**Fix**:
```bash
# Re-apply
plasma-apply-colorscheme BreezeDark  # reset first
plasma-apply-colorscheme AetherDark  # then apply

# Or clear cache and restart
rm -rf ~/.cache/plasma* 2>/dev/null
plasmashell --replace &>/dev/null & disown
```

---

### Fonts not showing

**Cause**: Font package not installed or font cache not refreshed.

**Fix**:
```bash
# Check if Inter is available
fc-list | grep -i inter

# If not found, install
sudo pacman -S ttf-inter

# Refresh cache
fc-cache -fv

# Log out and back in
```

---

### Latte Dock not starting

**Cause**: Latte Dock NG may not be properly installed or conflicts with other docks.

**Fix**:
```bash
# Check installation
pacman -Qi latte-dock-ng

# Start manually
latte-dock &

# Check logs
journalctl --user -u latte-dock --no-pager | tail -20

# If it crashes, reset config
rm -rf ~/.config/latte/
bash dock/setup.sh
latte-dock &
```

---

### SDDM theme doesn't show

**Cause**: SDDM config may not point to the right theme.

**Fix**:
```bash
# Check current theme
cat /etc/sddm.conf | grep Current
cat /etc/sddm.conf.d/*.conf 2>/dev/null | grep Current

# Ensure the theme directory exists
ls /usr/share/sddm/themes/aether/

# Re-apply
sudo bash sddm/install.sh
```

---

### Blur not working

**Cause**: Compositing might be disabled or using software renderer.

**Fix**:
```bash
# Check compositing
kwriteconfig6 --file kwinrc --group Compositing --key Enabled true
kwriteconfig6 --file kwinrc --group Compositing --key Backend OpenGL
kwriteconfig6 --file kwinrc --group Compositing --key GLCore true

# Re-enable blur
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true

# Reconfigure
qdbus6 org.kde.KWin /KWin reconfigure
```

---

### Cursor theme not changing

**Cause**: Cursor themes need to be set in multiple places (KDE + GTK + environment).

**Fix**:
```bash
# Set in KDE
plasma-apply-cursortheme Bibata-Modern-Ice

# Set in environment (add to ~/.config/plasma-workspace/env/cursor.sh)
mkdir -p ~/.config/plasma-workspace/env
echo 'export XCURSOR_THEME=Bibata-Modern-Ice' > ~/.config/plasma-workspace/env/cursor.sh
echo 'export XCURSOR_SIZE=24' >> ~/.config/plasma-workspace/env/cursor.sh

# Log out and back in
```

---

### GTK apps look different from Qt apps

**Cause**: GTK theme settings are separate from KDE.

**Fix**:
```bash
# Ensure breeze-gtk is installed
sudo pacman -S breeze-gtk

# Re-apply GTK settings
bash update.sh

# Check settings
cat ~/.config/gtk-3.0/settings.ini
cat ~/.config/gtk-4.0/settings.ini
```

For stubborn GTK4 apps (like Nautilus), ensure `gtk-application-prefer-dark-theme=true` is set.

---

### Fastfetch shows errors or doesn't run

**Fix**:
```bash
# Check installation
which fastfetch

# Install if missing
sudo pacman -S fastfetch

# Test with Aether config
fastfetch --config ~/.config/fastfetch/config.jsonc

# If JSON errors, validate the config
python -m json.tool ~/.config/fastfetch/config.jsonc
```

---

## Safe Recovery

### Full reset to pre-Aether state
```bash
bash restore.sh     # Interactive — pick a backup to restore
```

### Reset individual component
```bash
bash scripts/utilities/reset-component.sh colors
bash scripts/utilities/reset-component.sh panel
# Run without args to see all options
```

### Nuclear option (reset KDE completely)
> ⚠️ This resets ALL KDE settings, not just Aether's.
```bash
# Backup first!
bash backup.sh

# Reset KDE
rm -rf ~/.config/plasma-org.kde.plasma.desktop-appletsrc
rm -rf ~/.config/plasmashellrc
# Then log out and back in
```

## Getting Help

1. Check [Arch Wiki — KDE](https://wiki.archlinux.org/title/KDE)
2. Check [Arch Wiki — SDDM](https://wiki.archlinux.org/title/SDDM)
3. Check `journalctl --user -b` for KDE-related errors
4. Check `~/.xsession-errors` or `journalctl -b | grep sddm` for SDDM issues
