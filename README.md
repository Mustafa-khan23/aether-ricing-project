# Aether Ricing Project

<p align="center">
  <b>A cohesive, reliable, and non-destructive desktop rice for Arch Linux + KDE Plasma 6</b><br>
  <sub>Created by <b>Mustafa Khan</b></sub><br>
  <sub>Deep space palette • Subtle glassmorphism • Native Wayland dock • Safe one-command setup</sub>
</p>

---

## Overview

**Aether Ricing Project** is a complete, cohesive desktop customization system created by **Mustafa Khan** and engineered specifically for **Arch Linux** running **KDE Plasma 6**.

Unlike traditional "ricing" repositories that blindly overwrite user configurations or execute destructive desktop commands, Aether is built with strict **safety, reversibility, and modularity**:

- **Non-Destructive by Default**: Never wipes configuration files. An automated timestamped backup is generated prior to applying any changes.
- **Native Plasma 6 Bottom Dock**: Uses KDE Plasma 6's native floating panel system. Requires **zero AUR packages**, has no memory leaks, and runs natively on Wayland. (Latte Dock is supported as an optional alternative for existing setups).
- **Universal Digital Clock**: Purely locale-aware time and date formatting with zero hard-coded timezones, prayer times, or regional assumptions.
- **User-Level First**: Only the optional SDDM login theme requires `sudo`. Everything else installs strictly to standard user directories (`~/.local/share`, `~/.config`).
- **One-Command Restore & Uninstall**: Easily revert individual components or restore your complete desktop layout with `bash restore.sh` or `bash uninstall.sh`.

---

## Visual Previews

Screenshots of the Aether desktop environment are located in the `screenshots/` directory:

| Top Panel & Native Dock | Desktop View & Wallpaper |
|---|---|
| ![Aether Desktop](screenshots/aether-desktop.png) | ![Aether Desktop View](screenshots/aether-desktop-view.png) |

---

## Component Specifications

| Component | Architecture | Default Configuration |
|---|---|---|
| 🎨 **Color Scheme** | KDE Color Scheme | Custom `AetherDark` (deep navy `#060810`, cyan `#00D4FF` accent) |
| 🔤 **Typography** | Fontconfig / KDE Fonts | **Inter** (UI, 10pt) + **JetBrains Mono Nerd Font** (Terminal, 10pt) |
| 🖱️ **Icons & Cursor** | Papirus / Bibata | `Papirus-Dark` icon suite; `Bibata-Modern-Ice` (optional AUR cursor) |
| 🪟 **Window Manager** | KWin (Built-in) | Blur (strength 7), translucency, Magic Lamp minimize animation, 4 desktops |
| 📊 **Top Panel** | Plasma Scripting API | Arch launcher, window title, pager, system tray, universal digital clock |
| 🚀 **Bottom Dock** | Native Plasma 6 Panel | Centered, floating, dodge-windows auto-hide, Icons-Only Task Manager |
| 💻 **Terminal** | Konsole | `AetherDark` colorscheme + `Aether` profile (JetBrains Mono 12pt) |
| 🐚 **Shell Integration** | Zsh / Fastfetch | Sourced non-destructively into `~/.zshrc`; custom ASCII system summary |
| 📁 **GTK Consistency** | GTK 3 & GTK 4 | Breeze-Dark theme consistency, Inter font, Papirus-Dark icons |
| 🔐 **SDDM Login** | SDDM Drop-In (Optional) | Self-contained QML theme activated via `/etc/sddm.conf.d/10-aether-theme.conf` |

---

## System Requirements

### Supported Environments
- **Operating System**: Arch Linux (or verified derivatives such as EndeavourOS, Artix)
- **Desktop Environment**: KDE Plasma 6.x (`plasmashell --version >= 6.0`)
- **Display Server**: Wayland (recommended) or X11
- **Package Manager**: `pacman` (with optional `paru` or `yay` for AUR cursor)

### Unsupported Environments
- GNOME, XFCE, Hyprland, Sway, or i3 (Aether relies on KDE Plasma 6 APIs)
- Non-Arch distributions (Debian, Ubuntu, Fedora) without adapting package names

> **Note on Rolling Release**: Arch Linux updates continuously. Aether uses official upstream Plasma 6 APIs (`kwriteconfig6`, `plasma-apply-*`, and Qt6 DBus) to ensure stability across KDE updates.

---

## Safe Installation Workflow

### 1. Clone the Repository

```bash
git clone https://github.com/Mustafa-khan23/ArchLinux-Ricing-Scripts.git
cd ArchLinux-Ricing-Scripts
```

### 2. Run the Interactive Installer

```bash
bash install.sh
```

The installer will:
1. Verify system compatibility (Arch Linux, KDE Plasma 6, session type).
2. Display an installation plan and let you pick an installation profile.
3. Automatically back up all configurations that will be touched into `~/aether-backups/<timestamp>`.
4. Install missing official packages with confirmation.
5. Apply styling and configure the top panel and bottom dock safely.
6. Provide clear summary instructions.

---

## Installation Profiles

Run with `--profile` to select a pre-defined configuration level:

| Profile | Command | What It Installs |
|---|---|---|
| **Standard** *(Default)* | `bash install.sh` | Colors, fonts, icons, KWin blur, top panel, native dock, Konsole, Fastfetch |
| **Minimal** | `bash install.sh -p minimal` | Appearance only (colors, fonts, icons, KWin blur). Does not alter panels or docks. |
| **Full** | `bash install.sh -p full` | Standard + GTK consistency + SDDM login theme (prompts for `sudo`) |
| **Custom** | `bash install.sh -p custom` | Interactively prompts for every individual component |

### Previewing Changes (Dry-Run Mode)

To inspect what the installer will do without writing any changes to disk:

```bash
bash install.sh --dry-run
```

---

## Component-Level Setup

You can also run component scripts independently:

- **Typography & Fonts**: `bash fonts/install.sh`
- **Top Panel**: `bash panel/setup.sh`
- **Bottom Dock**: `bash dock/setup.sh [native|latte]`
- **Wallpaper Setter**: `bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg`
- **SDDM Login Theme**: `sudo bash sddm/install.sh`

---

## Safe Uninstallation & Recovery

Aether tracks every modification and never traps your desktop in an unrecoverable state.

### Reverting Aether Customizations

```bash
bash uninstall.sh
```

This removes project-installed color schemes, Konsole profiles, and shell additions, reverts your active theme to Breeze Dark, and offers to restore your pre-installation configuration from backup.

### Restoring from Backup

```bash
bash restore.sh
```

Presents an interactive menu of timestamped backups in `~/aether-backups/`. You can restore your entire pre-Aether desktop or selectively restore specific components (e.g., panels only, shell only).

### Resetting an Individual Component

```bash
bash scripts/utilities/reset-component.sh <component>
```
Available targets: `colors`, `fonts`, `icons`, `cursor`, `panel`, `dock`, `kwin`, `konsole`, `fastfetch`, `gtk`.

---

## Project Structure

```
ArchLinux-Ricing-Scripts/
├── install.sh                  # Primary installer (interactive, profile-based)
├── backup.sh                   # Independent timestamped backup generator
├── restore.sh                  # Interactive backup restoration utility
├── uninstall.sh                # Safe uninstaller (reverts customizations)
├── update.sh                   # Pulls repository updates and reapplies config
├── .gitignore                  # Prevents committing local backups and temporary files
│
├── config/
│   └── kvantum/                # Kvantum theme configuration (KvDark)
│
├── dock/                       # Bottom dock configurations
│   ├── README.md               # Detailed dock documentation
│   ├── setup.sh                # Dual-mode dock installer (Native Plasma 6 / Latte)
│   └── config/
│       └── Aether.layout.latte # Dynamic Latte layout (no hard-coded screens)
│
├── docs/                       # Complete documentation suite
│   ├── architecture.md         # System design and component interactions
│   ├── audit-report.md         # Safety audit findings and remediation record
│   ├── customization.md        # Guide to tweaking colors, fonts, and layouts
│   ├── installation.md         # In-depth installation instructions
│   ├── theme-spec.md           # Aether Design Specification (palette, tokens)
│   └── troubleshooting.md      # Recovery procedures and troubleshooting
│
├── fonts/                      # Typography management
│   ├── README.md               # Font requirements and installation guide
│   └── install.sh              # Font setup and application script
│
├── gtk/                        # GTK consistency configurations
│   ├── .gtkrc-2.0              # GTK 2 compatibility
│   └── settings/
│       ├── gtk3-settings.ini   # GTK 3 dark mode consistency
│       └── gtk4-settings.ini   # GTK 4 dark mode consistency
│
├── kde/                        # KDE Plasma configurations
│   ├── colors/
│   │   └── AetherDark.colors   # Official AetherDark color scheme
│   ├── kwin/
│   │   └── kwinrc              # KWin effects, blur, and virtual desktop setup
│   └── lockscreen/
│       └── kscreenlockerrc     # Safe user-level lock screen configuration
│
├── packages/                   # Package manifests
│   ├── official-packages.txt   # Curated official Arch Linux dependencies
│   └── aur-packages.txt        # Optional AUR packages (Bibata cursor, Latte)
│
├── panel/                      # Top panel configuration
│   ├── README.md               # Panel widget layout documentation
│   └── setup.sh                # Safe top panel setup script
│
├── screenshots/                # Desktop preview screenshots
│
├── scripts/
│   ├── lib/
│   │   └── common.sh           # Core shared library (logging, detection, backup)
│   ├── theme/
│   │   └── set-wallpaper.sh    # Dynamic desktop wallpaper setter
│   └── utilities/
│       └── reset-component.sh  # Component reset utility (restores KDE defaults)
│
├── sddm/                       # Canonical Aether SDDM login theme
│   ├── README.md               # SDDM installation and preview guide
│   ├── install.sh              # Safe drop-in SDDM installer (/etc/sddm.conf.d/)
│   └── theme/
│       └── aether/             # Self-contained QML login theme
│
├── shell/                      # Terminal shell integration
│   ├── fastfetch/
│   │   └── config.jsonc        # Clean system information display layout
│   └── zsh/
│       └── aether.zsh          # Dynamic aliases sourced by ~/.zshrc
│
├── terminal/                   # Terminal configurations
│   ├── README.md               # Terminal setup documentation
│   └── konsole/
│       ├── Aether.profile      # Konsole terminal profile
│       └── AetherDark.colorscheme # Konsole colors matching Aether palette
│
└── wallpapers/                 # Curated high-resolution wallpapers
    ├── README.md               # Wallpaper specifications and credits
    ├── desktop/                # Main desktop wallpaper
    ├── lockscreen/             # Lockscreen wallpaper
    └── sddm/                   # SDDM login wallpaper
```

---

## Contributing & License

Contributions are welcome! Please follow these principles:
- Maintain non-destructive, safe script behavior.
- Test scripts with `bash -n` and verify variable quoting.
- Never hard-code personal home directories, monitor connectors, or display scaling.
- Keep dependencies minimal and prefer user-level configurations.

### Third-Party Licenses & Attribution
- **Inter Font Family**: Designed by Rasmus Andersson (SIL Open Font License 1.1)
- **JetBrains Mono**: Designed by JetBrains (SIL Open Font License 1.1)
- **Papirus Icons**: Created by Papirus Development Team (GNU General Public License v3.0)
- **KDE Plasma & Breeze**: Copyright (C) KDE Community (LGPL-2.0 or later)
- **Wallpapers**: Sourced from Unsplash under the Unsplash License (Fabio Sasso)
- **Aether Ricing Project**: Copyright (c) 2026 Mustafa Khan. Licensed under the [MIT License](LICENSE).
