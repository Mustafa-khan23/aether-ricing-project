# Aether Ricing Project

<p align="center">
  <b>A cohesive, reliable, and non-destructive desktop rice for Arch Linux + KDE Plasma 6</b><br>
  <sub>Created by <b>Mustafa Khan</b></sub><br>
  <sub>Deep space palette • Subtle glassmorphism • Native Wayland dock • Multi-terminal support • Safe one-command setup</sub>
</p>

<p align="center">
  <a href="#system-prerequisites"><img src="https://img.shields.io/badge/Platform-Arch%20Linux-blue?logo=arch-linux&logoColor=white" alt="Arch Linux"></a>
  <a href="#system-prerequisites"><img src="https://img.shields.io/badge/KDE%20Plasma-6.x%20(Wayland%2FX11)-1D99F3?logo=kde&logoColor=white" alt="KDE Plasma 6"></a>
  <a href="#terminal-customization"><img src="https://img.shields.io/badge/Terminals-Konsole%20%7C%20Kitty%20%7C%20Ghostty%20%7C%20Alacritty-00D4FF" alt="Multi-Terminal"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License: MIT"></a>
</p>

---

## Table of Contents

1. [Overview](#overview)
2. [Visual Showcase](#visual-showcase)
3. [Component Specifications](#component-specifications)
4. [System Prerequisites](#system-prerequisites)
5. [Step-by-Step Installation](#step-by-step-installation)
   - [1. Prerequisites Check](#1-prerequisites-check)
   - [2. Clone the Repository](#2-clone-the-repository)
   - [3. Preview Changes (Dry-Run Mode)](#3-preview-changes-dry-run-mode)
   - [4. Run the Installer](#4-run-the-installer)
   - [5. Installation Profiles](#installation-profiles)
   - [6. Post-Installation Session Restart](#6-post-installation-session-restart)
6. [Modular Component Setup](#modular-component-setup)
   - [Terminal Customization](#terminal-customization)
   - [Shell & Prompt Customization](#shell--prompt-customization)
   - [Top Panel Setup](#top-panel-setup)
   - [Bottom Dock Setup](#bottom-dock-setup)
   - [SDDM Login Theme](#sddm-login-theme)
   - [Fonts & Typography](#fonts--typography)
   - [Dynamic Wallpaper Setter](#dynamic-wallpaper-setter)
7. [Customization & Tuning](#customization--tuning)
8. [Safety, Backup & Uninstallation](#safety-backup--uninstallation)
   - [Timestamped Automated Backups](#timestamped-automated-backups)
   - [Restoring Configurations (`restore.sh`)](#restoring-configurations-restoresh)
   - [Component-Level Reset (`reset-component.sh`)](#component-level-reset-reset-componentsh)
   - [Complete Uninstallation (`uninstall.sh`)](#complete-uninstallation-uninstallsh)
   - [Updating Aether (`update.sh`)](#updating-aether-updatesh)
9. [Project Structure](#project-structure)
10. [Documentation Index](#documentation-index)
11. [Contributing & License](#contributing--license)

---

## Overview

**Aether Ricing Project** is a complete, cohesive desktop customization system created by **Mustafa Khan** and engineered specifically for **Arch Linux** running **KDE Plasma 6**.

Unlike traditional "rices" that blindly overwrite personal configurations or execute destructive shell commands, Aether is built with strict **safety, reversibility, and modularity**:

- **Non-Destructive by Default**: Never wipes configuration files. An automated, timestamped backup is generated in `~/aether-backups/<timestamp>` before modifying any system or user state.
- **Native Plasma 6 Bottom Dock**: Uses KDE Plasma 6's native floating panel scripting. Requires **zero AUR packages**, produces zero memory leaks, and runs natively on Wayland. (Latte Dock is supported as an optional alternative for existing installations).
- **Multi-Terminal Support**: Full out-of-the-box support for **Konsole**, **Kitty**, **Ghostty**, and **Alacritty**, with unified Aether palette, 12px window padding, fontconfig integration, and selectable opacity styles (Solid, Translucent, Glassmorphic).
- **Modern Shell & Ergonomics**: Non-destructive Zsh configuration featuring a lean, high-performance Powerlevel10k theme, autosuggestions, syntax highlighting, fzf fuzzy search, eza, bat, and tmux styling.
- **Universal Digital Clock**: Purely locale-aware time and date formatting with zero hard-coded timezones, prayer times, or regional assumptions.
- **User-Level First**: Only the optional SDDM login theme requires `sudo`. All other assets install strictly to standard user directories (`~/.local/share`, `~/.config`).
- **Complete Reversibility**: Revert individual components with `scripts/utilities/reset-component.sh <component>` or restore your original desktop with `bash restore.sh` or `bash uninstall.sh`.

---

## Visual Showcase

Authentic captures taken natively from 1920×1080 sessions running on Arch Linux + KDE Plasma 6 using KDE Spectacle.

| Full Desktop Integration | Native Plasma 6 Bottom Dock & Papirus Icons |
|:---:|:---:|
| [![Full Desktop Overview](screenshots/implemented/01-desktop-overview.png)](screenshots/implemented/01-desktop-overview.png) | [![Floating Dock & Icons](screenshots/implemented/02-floating-dock-papirus-icons.png)](screenshots/implemented/02-floating-dock-papirus-icons.png) |
| *Top panel, floating bottom dock, Papirus-Dark icons, and deep space background* | *Native Plasma 6 floating dock, 12px margins, dark glass translucency, running pips* |

| Top Panel & Workspace Pager | Terminal Configuration & ANSI Swatches |
|:---:|:---:|
| [![Top Panel Workspaces](screenshots/implemented/04-top-panel-workspace-pager.png)](screenshots/implemented/04-top-panel-workspace-pager.png) | [![Terminal Specification](screenshots/implemented/06-terminal-configuration-spec.png)](screenshots/implemented/06-terminal-configuration-spec.png) |
| *Cyan workspace pager (`#00D4FF`), notification bell, and system tray* | *Aether 16-color ANSI palette, Fastfetch box structure, and Zsh aliases* |

For in-depth component breakdowns and additional captures, see [`screenshots/implemented/README.md`](screenshots/implemented/README.md).

---

## Component Specifications

| Component | Architecture | Default Configuration |
|---|---|---|
| 🎨 **Color Scheme** | KDE Color Scheme (`~/.local/share/color-schemes/`) | Custom `AetherDark` (deep navy `#060810`, cyan `#00D4FF` accent) |
| 🔤 **Typography** | Fontconfig / KDE Fonts (`~/.local/share/fonts/`) | **Inter** (UI, 10pt) + **JetBrains Mono NL Nerd Font** (Terminal, 12pt) |
| 🖱️ **Icons & Cursor** | Papirus-Dark / Breeze | `Papirus-Dark` icon suite; `Bibata-Modern-Ice` (optional AUR cursor) |
| 🪟 **Window Manager** | KWin (Built-in Plasma 6) | Blur (strength 7), translucency, Magic Lamp minimize animation, 4 desktops |
| 📊 **Top Panel** | Plasma Scripting API | Arch launcher, window title, workspace pager, system tray, universal digital clock |
| 🚀 **Bottom Dock** | Native Plasma 6 Panel | Centered, floating, dodge-windows auto-hide, Icons-Only Task Manager |
| 💻 **Terminal** | Konsole / Kitty / Ghostty / Alacritty | Unified Aether palette, 12px margins, blur & opacity support |
| 🐚 **Shell Integration** | Zsh / Powerlevel10k / Fastfetch | Non-destructive bounded block; Powerlevel10k prompt, autosuggestions, syntax highlighting, fzf |
| 📁 **GTK Consistency** | GTK 3 & GTK 4 (`~/.config/gtk-3.0`, `gtk-4.0`) | Breeze-Dark theme consistency, Inter font, Papirus-Dark icons |
| 🔐 **SDDM Login** | SDDM Drop-In (`/etc/sddm.conf.d/`) | Self-contained QML theme activated via `10-aether-theme.conf` |

---

## System Prerequisites

Aether is designed and thoroughly tested for **Arch Linux** and verified Arch derivatives:

- **Operating System**: Arch Linux, EndeavourOS, or Artix Linux
- **Desktop Environment**: KDE Plasma 6.x (`plasmashell --version >= 6.0`)
- **Display Server**: Wayland (recommended) or X11
- **Package Manager**: `pacman` (with optional `paru` or `yay` for AUR packages)
- **Core Utilities**: `git`, `base-devel`, `curl`

Verify your current environment with:
```bash
plasmashell --version  # Must output Plasma 6.0.0 or higher
echo $XDG_SESSION_TYPE # wayland (recommended) or x11
```

---

## Step-by-Step Installation

### 1. Prerequisites Check

Ensure base development packages and Git are installed:

```bash
sudo pacman -S --needed base-devel git curl
```

### 2. Clone the Repository

Clone the repository to your local machine:

```bash
git clone https://github.com/Mustafa-khan23/aether-ricing-project.git
cd aether-ricing-project
```

### 3. Preview Changes (Dry-Run Mode)

Before applying any changes, inspect every planned file modification and package installation without touching your disk:

```bash
bash install.sh --dry-run
```

### 4. Run the Installer

Launch the interactive installer:

```bash
bash install.sh
```

The installer will execute the following automated steps:
1. **System Verification**: Checks for Arch Linux, KDE Plasma 6, and current display server.
2. **Profile Selection**: Prompts you to pick an installation profile (Standard, Minimal, Full, or Custom).
3. **Automated Backup**: Generates a complete timestamped backup in `~/aether-backups/<timestamp>`.
4. **Package Installation**: Prompts to install missing packages from `packages/official-packages.txt`.
5. **Theme & Typography**: Copies `AetherDark.colors`, installs Inter and JetBrains Mono Nerd Font, and applies fonts.
6. **Panels & Dock**: Sets up the Aether top panel and native Plasma 6 floating dock.
7. **Terminals & Shell**: Configures detected terminal emulators (Konsole, Kitty, Ghostty, Alacritty) and Zsh shell integration.
8. **Final Summary**: Displays an overview of applied components and next steps.

### 5. Installation Profiles

Pass the `-p` or `--profile` flag to choose a pre-configured installation tier:

| Profile | Command | What It Installs |
|---|---|---|
| **Standard** *(Default)* | `bash install.sh` | Colors, fonts, icons, KWin blur, top panel, native dock, terminals, shell, Fastfetch |
| **Minimal** | `bash install.sh -p minimal` | Appearance only (colors, fonts, icons, KWin blur). Leaves panels, docks, and terminals untouched. |
| **Full** | `bash install.sh -p full` | Standard + GTK consistency + SDDM login theme (prompts for `sudo`) |
| **Custom** | `bash install.sh -p custom` | Interactively prompts for each individual component |

#### Non-Interactive Installation
For automated setup scripts or VM provisioning:
```bash
bash install.sh --profile standard --non-interactive
```

### 6. Post-Installation Session Restart

After installation completes, log out and log back in (or restart your session) to allow KDE Plasma, KWin window effects, and font caches to reload completely:

```bash
# Log out of KDE Plasma 6
qdbus6 org.kde.Shutdown /Shutdown logout
```

---

## Modular Component Setup

Every component can be configured, reconfigured, or tested independently at any time.

### Terminal Customization

Aether includes a dedicated terminal setup utility supporting **Konsole**, **Kitty**, **Ghostty**, and **Alacritty**:

```bash
# Launch interactive terminal setup wizard
bash terminal/setup.sh

# Configure all installed/supported terminal emulators at once
bash terminal/setup.sh --all

# Configure Kitty with glassmorphic opacity and set it as system default
bash terminal/setup.sh --kitty --opacity glass --default kitty

# Configure Konsole with translucent blur
bash terminal/setup.sh --konsole --opacity translucent

# Preview changes without modifying files
bash terminal/setup.sh --dry-run
```

**Opacity Modes:**
- `solid` (1.0): Opaque, maximum contrast.
- `translucent` (0.90, default): Subtle depth while preserving crisp text legibility.
- `glass` (0.85): Glassmorphic styling with background blur.

Refer to [`terminal/README.md`](terminal/README.md) for full terminal options.

### Shell & Prompt Customization

Configure Zsh, Powerlevel10k, shell plugins, and CLI tools non-destructively:

```bash
# Launch interactive shell configuration
bash shell/setup.sh

# Configure shell and set Zsh as your default login shell
bash shell/setup.sh --chsh

# Configure shell without Powerlevel10k theme
bash shell/setup.sh --no-p10k
```

**What it sets up:**
- Curated Powerlevel10k prompt configuration ([`shell/zsh/.p10k.zsh`](shell/zsh/.p10k.zsh)) with instant prompt, Git status, and execution timers.
- Bounded integration block in `~/.zshrc` sourcing [`shell/zsh/aether.zsh`](shell/zsh/aether.zsh) (non-destructive; existing `.zshrc` is preserved).
- Syntax highlighting and autosuggestions via official packages.
- Fastfetch system summary ([`shell/fastfetch/config.jsonc`](shell/fastfetch/config.jsonc)).
- Tmux multiplexer styling ([`shell/tmux/tmux.conf`](shell/tmux/tmux.conf)) with cyan status bar.
- Btop theme ([`shell/btop/aether.theme`](shell/btop/aether.theme)).

### Top Panel Setup

Configures the clean top panel with Arch application launcher, window title, workspace pager, system tray, and universal digital clock (preserves existing bottom docks by default; pass `--replace-all` to replace all panels):

```bash
bash panel/setup.sh
```

### Bottom Dock Setup

Configures the centered, floating 56px bottom dock with dodge-windows auto-hide:

```bash
# Install native KDE Plasma 6 floating dock (recommended, zero AUR dependencies)
bash dock/setup.sh --native

# Optional: Configure Latte Dock layout if you use Latte Dock
bash dock/setup.sh --latte
```

### SDDM Login Theme

Installs the self-contained Aether SDDM login theme via a system drop-in file:

```bash
# Installs theme to /usr/share/sddm/themes/aether and creates /etc/sddm.conf.d/10-aether-theme.conf
sudo bash sddm/install.sh
```

### Fonts & Typography

Downloads and installs the Inter UI font and JetBrains Mono Nerd Font, then updates fontconfig caches:

```bash
bash fonts/install.sh
```

### Dynamic Wallpaper Setter

Applies the official Aether wallpaper to your active Plasma 6 desktop and/or lockscreen:

```bash
# Set desktop wallpaper
bash scripts/theme/set-wallpaper.sh wallpapers/desktop/default.jpg

# Set lockscreen wallpaper
bash scripts/theme/set-wallpaper.sh --lockscreen wallpapers/lockscreen/default.jpg

# Set both desktop and lockscreen wallpapers
bash scripts/theme/set-wallpaper.sh --all wallpapers/desktop/default.jpg
```

---

## Customization & Tuning

### Color Palette

The Aether design language utilizes a deep space palette with high-contrast electric accents:

| Token | Hex Value | Role |
|---|---|---|
| **Background Primary** | `#060810` | Deep cosmic black for desktop and panels |
| **Surface Translucent** | `#0C0F1C` | Window surfaces, terminal backgrounds, dock surface |
| **Card / Surface Dark** | `#121626` | Input fields, active list items, dialog backgrounds |
| **Accent Primary** | `#00D4FF` | Signature electric cyan for active tabs, cursor, prompts, sliders |
| **Foreground Primary** | `#F5F8FF` | Crisp high-contrast text and headers |
| **Foreground Secondary** | `#AFB6C8` | Subtitles, muted labels, timestamps |
| **Success / Warning / Error** | `#46C476` / `#E5C07B` / `#EB4048` | Status indicators and terminal ANSI colors |

For complete token definitions and design rules, refer to [`docs/theme-spec.md`](docs/theme-spec.md) and [`docs/customization.md`](docs/customization.md).

---

## Safety, Backup & Uninstallation

Aether never traps your desktop in an irreversible state.

### Timestamped Automated Backups

Run the backup script directly at any time:

```bash
bash backup.sh
```

Backups are timestamped and preserved in `~/aether-backups/YYYYMMDD_HHMMSS/`. Each backup contains:
- `kdeglobals`, `kwinrc`, `plasmashellrc`, `plasma-org.kde.plasma.desktop-appletsrc`
- Terminal configurations (`konsole/`, `kitty/`, `ghostty/`, `alacritty/`)
- Shell files (`~/.zshrc`, `~/.p10k.zsh`, `~/.tmux.conf`)
- GTK settings (`gtk-3.0/settings.ini`, `gtk-4.0/settings.ini`)

### Restoring Configurations (`restore.sh`)

To roll back customizations from any previous backup:

```bash
# Interactive backup & scope selection
bash restore.sh

# Non-interactive full restore from the latest backup
bash restore.sh --latest --scope all --non-interactive
```

`restore.sh` supports both interactive and scripted restoration:
- Select from all available backups in `~/aether-backups/` (or pass `--latest`).
- Choose **Full Restore** (`--scope all`) or **Selective Restore** (`kde`, `dock`, `shell`, `terminal`, `gtk`, `kvantum`, `cli`).

### System Health Check & Testing

Verify your installed Aether components or run the automated sandboxed test suite:

```bash
# Inspect environment, installed themes, and backup status (alias: rice-doctor)
bash scripts/utilities/health-check.sh

# Run syntax, config schema, and sandboxed workflow tests
bash tests/test-suite.sh
```

### Component-Level Reset (`reset-component.sh`)

Reset any single component to KDE defaults without affecting the rest of your system:

```bash
bash scripts/utilities/reset-component.sh <component>
```

**Supported targets:**

```
  colors      - Reset color scheme to BreezeDark
  fonts       - Reset fonts to standard KDE defaults (Noto Sans)
  icons       - Reset icons to Breeze
  cursor      - Reset cursor to Breeze
  panel       - Restore standard KDE Plasma default panel
  dock        - Stop and disable Latte Dock autostart
  kwin        - Reset KWin window effects to defaults
  lockscreen  - Reset lockscreen wallpaper & grace defaults
  konsole     - Remove Aether Konsole profile and colors
  kitty       - Remove Aether Kitty configuration and theme
  ghostty     - Remove Aether Ghostty configuration and theme
  alacritty   - Remove Aether Alacritty configuration and theme
  zsh         - Remove Aether block from ~/.zshrc and ~/.p10k.zsh
  tmux        - Remove Aether ~/.tmux.conf
  fastfetch   - Remove Aether fastfetch configuration
  btop        - Remove Aether btop theme
  gtk         - Reset GTK settings to Breeze defaults
```

### Complete Uninstallation (`uninstall.sh`)

To completely remove all Aether customizations and restore Breeze Dark defaults:

```bash
bash uninstall.sh
```

`uninstall.sh` safely removes Aether color schemes, fonts, terminal profiles, and shell additions, restores standard KDE panels, and offers to restore your pre-installation configuration.

### Updating Aether (`update.sh`)

To pull the latest updates from GitHub and reapply configurations without losing personal customizations:

```bash
bash update.sh
```

---

## Project Structure

```
aether-ricing-project/
├── .gitattributes              # LF line-ending normalization and binary file tracking
├── .gitignore                  # Excludes local backups, logs, and temporary files
├── LICENSE                     # MIT License
├── README.md                   # Primary documentation and user guide
├── backup.sh                   # Independent timestamped backup utility
├── install.sh                  # Interactive profile-based installer
├── restore.sh                  # Interactive backup restoration utility
├── uninstall.sh                # Safe uninstaller (reverts to KDE defaults)
├── update.sh                   # Fetches remote updates and reapplies config
│
├── config/
│   └── kvantum/
│       └── kvantum.kvconfig    # Kvantum theme configuration (KvDark)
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
│   ├── phase-5-desktop-appearance-todo.md # Phase 5 appearance roadmap & audit
│   ├── terminal-phase-todo.md  # Terminal phase audit and implementation roadmap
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
│   └── aur-packages.txt        # Optional AUR packages (Bibata cursor, Ghostty)
│
├── panel/                      # Top panel configuration
│   ├── README.md               # Panel widget layout documentation
│   └── setup.sh                # Safe top panel setup script
│
├── screenshots/                # Showcase and reference screenshots
│   ├── aether-desktop.png
│   ├── aether-desktop-view.png
│   ├── aether-desktop-phase2.png
│   ├── aether-desktop-updated.png
│   ├── aether-desktop-ethernet-hotspot.png
│   ├── implemented/            # Verified native Spectacle captures (6 PNGs + README)
│   │   ├── 01-desktop-overview.png
│   │   ├── 02-floating-dock-papirus-icons.png
│   │   ├── 03-top-panel-universal-clock.png
│   │   ├── 04-top-panel-workspace-pager.png
│   │   ├── 05-desktop-window-steam.png
│   │   ├── 06-terminal-configuration-spec.png
│   │   └── README.md
│   └── terminal/               # Terminal capture checklist & specs
│       └── README.md
│
├── scripts/
│   ├── lib/
│   │   └── common.sh           # Core shared library (logging, detection, backup)
│   ├── theme/
│   │   └── set-wallpaper.sh    # Dynamic desktop & lockscreen wallpaper setter
│   └── utilities/
│       ├── health-check.sh     # Non-destructive environment & component diagnostics
│       └── reset-component.sh  # Component reset utility (restores KDE defaults)
│
├── tests/
│   └── test-suite.sh           # Automated syntax, schema, and sandboxed workflow tests
│
├── sddm/                       # Canonical Aether SDDM login theme
│   ├── README.md               # SDDM installation and preview guide
│   ├── install.sh              # Safe drop-in SDDM installer (/etc/sddm.conf.d/)
│   └── theme/
│       └── aether/
│           ├── Main.qml        # SDDM QML login interface
│           ├── background.png  # High-definition SDDM background wallpaper
│           ├── metadata.desktop
│           └── theme.conf      # Theme configuration (Background=background.png)
│
├── shell/                      # Terminal shell integration
│   ├── setup.sh                # Standalone shell, prompt & plugin setup orchestrator
│   ├── btop/
│   │   └── aether.theme        # btop resource monitor theme
│   ├── fastfetch/
│   │   └── config.jsonc        # Clean system information display layout
│   ├── tmux/
│   │   └── tmux.conf           # Styled tmux multiplexer with Aether status line
│   └── zsh/
│       ├── .p10k.zsh           # Curated Powerlevel10k theme configuration
│       ├── aether.zsh          # Aliases, fzf, and rice helpers sourced by ~/.zshrc
│       ├── plugins.zsh         # Zero-overhead native package plugin loader
│       └── zshrc.template      # Default clean ~/.zshrc for new installations
│
├── terminal/                   # Terminal configurations
│   ├── README.md               # Terminal setup documentation
│   ├── setup.sh                # Standalone terminal setup & switcher script
│   ├── alacritty/
│   │   ├── aether.toml         # Alacritty color scheme
│   │   └── alacritty.toml      # Alacritty main configuration
│   ├── ghostty/
│   │   ├── config              # Ghostty main configuration
│   │   └── themes/
│   │       └── aether          # Ghostty color scheme
│   ├── kitty/
│   │   ├── aether-theme.conf   # Kitty color scheme
│   │   └── kitty.conf          # Kitty main configuration
│   └── konsole/
│       ├── Aether.profile      # Konsole terminal profile (uses $SHELL)
│       ├── AetherDark.colorscheme     # Solid Konsole colors
│       └── AetherDarkBlur.colorscheme # Translucent/blurred Konsole colors
│
└── wallpapers/                 # Curated high-resolution wallpapers
    ├── README.md               # Wallpaper specifications and credits
    ├── desktop/
    │   └── default.jpg         # Primary desktop wallpaper (6000×4000)
    ├── lockscreen/
    │   └── default.jpg         # Lock screen wallpaper (6000×4000)
    └── sddm/
        └── default.jpg         # SDDM login wallpaper (6000×4000)
```

---

## Documentation Index

| Document | Purpose |
|---|---|
| [`docs/installation.md`](docs/installation.md) | In-depth installation guide and manual step-by-step procedures |
| [`docs/architecture.md`](docs/architecture.md) | System architecture, script dependency graph, and execution flow |
| [`docs/theme-spec.md`](docs/theme-spec.md) | Full Aether Design Specification (color tokens, typography, spacing) |
| [`docs/customization.md`](docs/customization.md) | Customization reference for tweaking colors, blur, fonts, and panels |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | Diagnostic steps and recovery procedures |
| [`docs/terminal-phase-todo.md`](docs/terminal-phase-todo.md) | Terminal phase technical roadmap and audit |
| [`docs/phase-5-desktop-appearance-todo.md`](docs/phase-5-desktop-appearance-todo.md) | KDE Plasma 6 Desktop Appearance phase specification |
| [`screenshots/implemented/README.md`](screenshots/implemented/README.md) | Verified visual captures and component showcase |
| [`screenshots/terminal/README.md`](screenshots/terminal/README.md) | Terminal capture specifications and checklist |
| [`terminal/README.md`](terminal/README.md) | Terminal configuration options and emulator guides |
| [`dock/README.md`](dock/README.md) | Native Plasma 6 dock vs Latte Dock setup guide |
| [`panel/README.md`](panel/README.md) | Top panel widget configuration |
| [`fonts/README.md`](fonts/README.md) | Font installation and fontconfig specifications |
| [`sddm/README.md`](sddm/README.md) | SDDM login theme setup and drop-in configuration |

---

## Contributing & License

Contributions are welcome! When submitting pull requests, please follow these principles:
- Maintain non-destructive, safe script behavior with automated backups.
- Validate POSIX compatibility and run `bash -n` on all shell scripts.
- Never hard-code personal home directories, monitor connectors, or display scaling.
- Keep dependencies minimal and favor native user-level KDE Plasma 6 APIs.

### Third-Party Licenses & Attribution
- **Inter Font Family**: Designed by Rasmus Andersson (SIL Open Font License 1.1)
- **JetBrains Mono**: Designed by JetBrains (SIL Open Font License 1.1)
- **Papirus Icons**: Created by Papirus Development Team (GNU General Public License v3.0)
- **KDE Plasma & Breeze**: Copyright (C) KDE Community (LGPL-2.0 or later)
- **Wallpapers**: Sourced from Unsplash under the Unsplash License (Fabio Sasso)
- **Aether Ricing Project**: Copyright (c) 2026 Mustafa Khan. Licensed under the [MIT License](LICENSE).
