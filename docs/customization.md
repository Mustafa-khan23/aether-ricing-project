# Aether Ricing Project — Customization Guide

## Changing Colors

### Quick: Change the accent color

The Aether accent is `#00D4FF` (cyan). To change it:

1. Edit `kde/colors/AetherDark.colors`
2. Replace all instances of `0,212,255` with your new RGB values
3. Re-apply:
   ```bash
   cp kde/colors/AetherDark.colors ~/.local/share/color-schemes/
   plasma-apply-colorscheme AetherDark
   ```

### Using KDE System Settings

System Settings → Colors → pick AetherDark → Edit → modify individual elements.

### GTK consistency

After changing KDE colors, update `gtk/settings/gtk3-settings.ini` and `gtk4-settings.ini` to match, then:
```bash
bash update.sh
```

## Changing Wallpaper

```bash
# Desktop
bash scripts/theme/set-wallpaper.sh path/to/wallpaper.jpg

# Lockscreen — edit kde/lockscreen/kscreenlockerrc and point Image to your file

# SDDM — place in wallpapers/sddm/ and re-run
sudo bash sddm/install.sh
```

## Changing Fonts

Edit `install.sh` or use `kwriteconfig6` directly:

```bash
kwriteconfig6 --file kdeglobals --group General --key font "YourFont,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
```

Refresh: log out and back in, or run:
```bash
qdbus6 org.kde.KWin /KWin reconfigure
```

## Changing Icons

```bash
kwriteconfig6 --file kdeglobals --group Icons --key Theme "Your-Icon-Theme"
```

## Adding/Removing Panel Widgets

Edit `panel/setup.sh` → add/remove `topPanel.addWidget()` calls, then:
```bash
bash panel/setup.sh
```

Available widgets:
- `org.kde.plasma.kickoff` — App launcher
- `org.kde.plasma.pager` — Workspace pager
- `org.kde.plasma.systemtray` — System tray
- `org.kde.plasma.digitalclock` — Clock
- `org.kde.plasma.panelspacer` — Spacer
- `org.kde.plasma.icontasks` — Task manager
- `org.kde.plasma.marginsseparator` — Separator

## Changing Panel Position

Edit `panel/setup.sh`:
```javascript
topPanel.location = "bottom"; // options: "top", "bottom", "left", "right"
topPanel.height = 40;         // height in pixels
```

## Configuring the Dock

Right-click the dock → Settings:
- **Appearance**: Icon size, magnification, spacing
- **Behavior**: Visibility mode, dodge active window
- **Layout**: Add/remove pinned apps

## Resetting Individual Components

```bash
bash scripts/utilities/reset-component.sh colors
bash scripts/utilities/reset-component.sh fonts
bash scripts/utilities/reset-component.sh panel
bash scripts/utilities/reset-component.sh kwin
# etc.
```

Run without arguments to see all available components.

## KWin Effects

Enable/disable effects:
```bash
# Enable
kwriteconfig6 --file kwinrc --group Plugins --key wobblywindowsEnabled true

# Disable
kwriteconfig6 --file kwinrc --group Plugins --key wobblywindowsEnabled false

# Apply
qdbus6 org.kde.KWin /KWin reconfigure
```

## Virtual Desktops

```bash
# Change number of desktops
kwriteconfig6 --file kwinrc --group Desktops --key Number 6
qdbus6 org.kde.KWin /KWin reconfigure
```

## Creating Your Own Color Variant

1. Copy `kde/colors/AetherDark.colors` to `kde/colors/YourTheme.colors`
2. Edit the `[General]` section: change `Name` and `ColorScheme`
3. Modify RGB values throughout
4. Install:
   ```bash
   cp kde/colors/YourTheme.colors ~/.local/share/color-schemes/
   plasma-apply-colorscheme YourTheme
   ```
