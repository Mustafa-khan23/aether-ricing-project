# Aether Ricing Project — Panel Configuration

The Aether top panel provides a minimal, information-dense status bar matching the deep space aesthetic of the rice.

---

## Layout

```
[🏛 Arch Launcher] [Window Title] —————————————— [Workspace Pager] [System Tray] [Clock]
```

## Widgets (Left to Right)

1. **Application Launcher (Kickoff)** — Clean Arch Linux branding
2. **Window Title** — Displays the active window title (optional; requires `kdeplasma-addons`)
3. **Panel Spacer** — Expands flexibly to push controls to the right
4. **Virtual Desktop Pager** — Roman numerals (I, II, III, IV) for workspaces
5. **System Tray** — Network, Volume, Bluetooth, Battery, and Notifications
6. **Universal Digital Clock** — Clean 24h/12h digital time + short date according to system locale

---

## Safety Architecture

- **Automatic Pre-Run Backup**: Every execution automatically backs up `~/.config/plasma-org.kde.plasma.desktop-appletsrc` before modifying panel layouts.
- **Confirmation Guard**: Detects existing panels and asks before replacing.
- **Recovery Fallback**: If script evaluation fails, instructions and automatic commands are provided to restore the backup or load KDE Plasma's default panel template (`loadTemplate("org.kde.plasma.desktop.defaultPanel")`).
- **Locale Neutrality**: Pure universal digital clock formatting with zero hardcoded locations, prayer times, or external schedule dependencies.

---

## Usage

```bash
# Apply top panel layout safely
bash panel/setup.sh
```

## How to Customize

- **Height**: Change `panel.height = 32;` in `panel/setup.sh` or edit directly in Plasma's edit mode.
- **Clock Format**: Configure via Right-click Clock → "Configure Digital Clock...".
