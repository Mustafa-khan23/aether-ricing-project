# Aether — Arch KDE Rice

<p align="center">
  <b>A cohesive, premium, modern rice for Arch Linux + KDE Plasma 6</b><br>
  <sub>Deep space aesthetic • Subtle transparency • Smooth animations • One-command setup</sub>
</p>

---

## Overview

**Aether** is a complete KDE Plasma 6 rice built as a proper dotfiles project. Every component — panel, dock, SDDM login, terminal, shell, GTK/Qt apps — follows a single [design specification](docs/theme-spec.md) to create a genuinely cohesive desktop experience.

### Design Philosophy

- **Dark by conviction** — Deep navy-black palette, not generic dark grey
- **Cyan as a whisper** — `#00D4FF` accent appears only where it matters
- **Subtlety over flash** — Gentle transparency and blur, never excessive
- **Smooth interactions** — Everything animates, nothing teleports
- **Professional** — A desktop you'd be proud to use at work

## Features

| Component | Status | Description |
|---|---|---|
| 🎨 Color Scheme | ✅ | Custom `AetherDark` scheme — deep navy + cyan accent |
| 📊 Panel | ✅ | Top panel with launcher, tray, clock, workspaces |
| 🚀 Dock | ✅ | macOS-style bottom dock via Latte Dock NG |
| 🔐 SDDM | ✅ | Matching login theme with blur backdrop |
| 🪟 KWin | ✅ | Blur, transparency, Magic Lamp, smooth transitions |
| 💻 Terminal | ✅ | Konsole theme matching Aether colors |
| 🐚 Shell | ✅ | Zsh + P10k + fastfetch integration |
| 🖼️ Wallpapers | ✅ | Managed desktop/lockscreen/SDDM wallpapers |
| 🔤 Fonts | ✅ | Inter (UI) + JetBrains Mono Nerd (terminal) |
| 🖱️ Cursor | ✅ | Bibata Modern Ice |
| 📁 GTK/Qt | ✅ | Consistent dark appearance across toolkits |

## Quick Start

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/My-ArchScripts.git ~/My-ArchScripts
cd ~/My-ArchScripts

# Backup your current setup first
./backup.sh

# Install everything (interactive, safe)
./install.sh
```

## Project Structure

```
My-ArchScripts/
├── install.sh              # Main installer (interactive, safe)
├── uninstall.sh            # Clean removal of Aether changes
├── backup.sh               # Backup current KDE/shell/GTK config
├── restore.sh              # Restore from backup
├── update.sh               # Pull updates and re-apply
│
├── packages/               # Package lists
│   ├── official-packages.txt
│   └── aur-packages.txt
│
├── panel/                  # KDE panel configuration
│   └── setup.sh
│
├── dock/                   # Latte Dock NG layout
│   └── config/
│
├── sddm/                  # SDDM login theme (requires root)
│   ├── theme/aether/
│   └── install.sh
│
├── kde/                    # KDE configuration files
│   ├── colors/             # AetherDark.colors
│   ├── kwin/               # Window manager effects
│   ├── plasma/             # Desktop settings
│   ├── lockscreen/         # Lock screen config
│   └── widgets/            # Widget configurations
│
├── terminal/               # Terminal configurations
│   └── konsole/            # Konsole color scheme + profile
│
├── shell/                  # Shell configuration
│   ├── zsh/                # Aether additions for .zshrc
│   ├── p10k/               # P10k color overrides
│   └── fastfetch/          # Fastfetch config
│
├── gtk/                    # GTK consistency
│   └── settings/
│
├── wallpapers/             # Wallpaper management
│   ├── desktop/
│   ├── lockscreen/
│   └── sddm/
│
├── fonts/                  # Font management
│   └── install.sh
│
├── scripts/                # Utility scripts
│   ├── utilities/
│   ├── theme/
│   └── backup/
│
├── config/                 # Generated configs (applied on install)
│
├── screenshots/            # Visual documentation
│
└── docs/                   # Documentation
    ├── theme-spec.md       # Design specification
    ├── architecture.md
    ├── installation.md
    ├── customization.md
    └── troubleshooting.md
```

## Requirements

- **Arch Linux** with KDE Plasma 6
- **Wayland** or X11 session
- AUR helper (`yay` or `paru`)
- ~500MB disk space for themes, fonts, and icons

## Safety

- All changes are backed up before modification
- User-level configuration only (except SDDM, which requires explicit approval)
- `uninstall.sh` reverts only what this project installed
- No system-critical files are modified
- No bootloader/kernel/GPU changes

## Documentation

- [Theme Specification](docs/theme-spec.md) — Colors, fonts, spacing, blur values
- [Architecture](docs/architecture.md) — How the project is organized
- [Installation Guide](docs/installation.md) — Step-by-step setup
- [Customization](docs/customization.md) — How to modify colors, wallpapers, widgets
- [Troubleshooting](docs/troubleshooting.md) — Common issues and fixes

## License

This rice configuration is provided as-is for personal use. Third-party themes, icons, and fonts retain their original licenses.

---

<p align="center">
  <sub>Built for Arch Linux • KDE Plasma 6 • Wayland</sub>
</p>
