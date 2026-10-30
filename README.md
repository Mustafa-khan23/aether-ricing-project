# Aether Ricing Project

<p align="center">
  <b>A cohesive, reliable, and non-destructive desktop rice for Arch Linux + KDE Plasma 6</b><br>
  <sub>Created by <b>Mustafa Khan</b></sub><br>
  <sub>Deep space palette • Subtle glassmorphism • Native Wayland dock • Multi-terminal support • Safe one-command setup</sub>
</p>

---

## Overview

**Aether Ricing Project** is a complete, cohesive desktop customization system created by **Mustafa Khan** and engineered specifically for **Arch Linux** running **KDE Plasma 6**.

Unlike traditional "ricing" repositories that blindly overwrite user configurations or execute destructive desktop commands, Aether is built with strict **safety, reversibility, and modularity**:

- **Non-Destructive by Default**: Never wipes configuration files. An automated timestamped backup is generated prior to applying any changes.
- **Native Plasma 6 Bottom Dock**: Uses KDE Plasma 6's native floating panel system. Requires **zero AUR packages**, has no memory leaks, and runs natively on Wayland. (Latte Dock is supported as an optional alternative for existing setups).
- **Multi-Terminal Support**: Full out-of-the-box configurations for **Konsole**, **Kitty**, **Ghostty**, and **Alacritty**, with unified Aether palette, typography, padding, and blur/opacity toggles.
- **Modern Shell & Ergonomics**: Non-destructive Zsh configuration featuring a lean, high-performance Powerlevel10k theme, autosuggestions, syntax highlighting, fzf integration, eza, bat, and tmux styling.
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
| 💻 **Terminal** | Konsole / Kitty / Ghostty / Alacritty | Modular Aether palette, 12px margins, blur & opacity support |
| 🐚 **Shell Integration** | Zsh / Powerlevel10k / Fastfetch | Non-destructive bounded block; Powerlevel10k prompt, autosuggestions, syntax highlighting, fzf |
| 📁 **GTK Consistency** | GTK 3 & GTK 4 | Breeze-Dark theme consistency, Inter font, Papirus-Dark icons |
| 🔐 **SDDM Login** | SDDM Drop-In (Optional) | Self-contained QML theme activated via `/etc/sddm.conf.d/10-aether-theme.conf` |

---

## Terminal Customization

Aether provides a modular, cohesive, and beginner-friendly terminal customization system. Rather than enforcing a single emulator or terminal configuration, Aether delivers first-class support for four modern terminal emulators (**Konsole**, **Kitty**, **Ghostty**, and **Alacritty**), coupled with an optimized **Zsh** environment, a customized **Powerlevel10k** prompt, Nerd Fonts, glyphs, dynamic opacity, background blur, and a suite of modern CLI productivity tools.

Users have complete autonomy to choose their preferred terminal emulator, adjust background transparency, or pick individual shell enhancements without being locked into a monolithic configuration.

### Visual Previews

All four emulators share the unified Aether design specification, featuring `#0C0F1C` deep-navy backgrounds, `#00D4FF` cyan accents, 12px window padding, and JetBrains Mono NL Nerd Font typography:

| Konsole (KDE Native) | Kitty (GPU / Tabs) |
|:---:|:---:|
| [![Konsole Preview](screenshots/terminal/konsole.png)](screenshots/terminal/) | [![Kitty Preview](screenshots/terminal/kitty.png)](screenshots/terminal/) |
| *Konsole with AetherDarkBlur (0.85 opacity + KWin blur) and Fastfetch summary* | *Kitty with slanted powerline tabs, 0.90 opacity, and eza icon directory listing* |

| Ghostty (Wayland Native) | Alacritty (Minimal GPU) |
|:---:|:---:|
| [![Ghostty Preview](screenshots/terminal/ghostty.png)](screenshots/terminal/) | [![Alacritty Preview](screenshots/terminal/alacritty.png)](screenshots/terminal/) |
| *Ghostty running native Wayland with cyan bar cursor and btop resource monitor* | *Alacritty in modern TOML format running inside an Aether-styled tmux session* |

> **Screenshot Capture Status**: The preview assets above are documented in [`screenshots/terminal/README.md`](screenshots/terminal/README.md). If you are capturing fresh screenshots from an active desktop session, refer to the [Screenshot Capture Checklist](screenshots/terminal/README.md#capture-checklist-todo) for recommended dimensions and command states.

---

### Feature Highlights

#### 1. Shell & Prompt Customization
- **Zsh & Oh My Zsh Compatibility**: Works out of the box with standard Zsh and supports existing Oh My Zsh installations. A clean [`zshrc.template`](shell/zsh/zshrc.template) is provided for fresh setups, while existing setups are safely updated using bounded blocks.
- **Powerlevel10k Theme**: Curated configuration ([`shell/zsh/.p10k.zsh`](shell/zsh/.p10k.zsh)) featuring instant prompt startup, cyan prompt symbols (`❯`), clean Git status indicators, execution timers, and transient prompt mode to keep terminal history clean.
- **Shell Plugins**: Integrated `zsh-autosuggestions` (styled in muted slate grey) and `zsh-syntax-highlighting` (mapped to Aether cyan, yellow, green, and red tokens) loaded via zero-overhead native Arch packages.

#### 2. Typography & Visual Aesthetics
- **Nerd Fonts & Icons**: Standardized on `JetBrains Mono NL Nerd Font` (12pt) across all four emulators, ensuring flawless rendering of Powerlevel10k glyphs, file icons, and git branch symbols.
- **Configurable Opacity & Blur**:
  - *Solid (1.0)*: Maximum readability and sunlight contrast.
  - *Translucent (0.90, Default)*: Subtle depth while preserving crisp text legibility.
  - *Glassmorphic (0.85 + Blur)*: Seamlessly blends with KDE Plasma 6's blurred translucent panels.
- **Standardized Padding & Cursor**: 12px uniform window margins matching the Aether spacing scale, with cyan blinking cursors across all emulators.

#### 3. CLI Productivity & System Information
- **Fastfetch**: Custom cyan ASCII box layout with complete hardware, kernel, DE/WM, and package statistics ([`shell/fastfetch/config.jsonc`](shell/fastfetch/config.jsonc)).
- **Neofetch & Macchina**: Includes backwards-compatible `neofetch` alias pointing to `fastfetch`, and documented support for `macchina`.
- **Modern CLI Replacements**: Pre-configured aliases for `eza` (modern `ls` with git status and icons), `bat` (syntax-highlighted pager), and `zoxide` (`z` smart directory jumping).
- **FZF Fuzzy Finder**: Styled with custom Aether color matching for interactive command history search and fuzzy path completion.
- **Tmux Multiplexer**: Custom [`shell/tmux/tmux.conf`](shell/tmux/tmux.conf) with truecolor support, mouse navigation, and an Aether cyan status line.
- **Btop Resource Monitor**: Matching color gradient theme ([`shell/btop/aether.theme`](shell/btop/aether.theme)) for CPU, memory, network, and process graphs.

---

### Terminal Documentation & Setup

You can configure and customize your terminal environment independently at any time without running a full desktop installation:

- **Terminal Setup Guide**: Detailed manual and automated configuration instructions in [`terminal/README.md`](terminal/README.md).
- **Interactive Terminal Setup**:
  ```bash
  # Launch the interactive terminal configuration wizard
  bash terminal/setup.sh

  # Or configure a specific emulator directly:
  bash terminal/setup.sh --kitty --opacity glass --default kitty
  ```
- **Interactive Shell & Prompt Setup**:
  ```bash
  # Configure Zsh, Powerlevel10k, plugins, and aliases non-destructively
  bash shell/setup.sh
  ```
- **Component Customization Guide**: Learn how to tweak terminal colors, fonts, and window opacity in [`docs/customization.md`](docs/customization.md).
- **Terminal Phase Architecture**: Full technical audit and implementation roadmap in [`docs/terminal-phase-todo.md`](docs/terminal-phase-todo.md).

---

## System Requirements

### Supported Environments
- **Operating System**: Arch Linux (or verified derivatives such as EndeavourOS, Artix)
- **Desktop Environment**: KDE Plasma 6.x (`plasmashell --version >= 6.0`)
- **Display Server**: Wayland (recommended) or X11
- **Package Manager**: `pacman` (with optional `paru` or `yay` for AUR packages)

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
5. Apply styling and configure the top panel, bottom dock, terminal emulators, and shell safely.
6. Provide clear summary instructions.

---

## Installation Profiles

Run with `--profile` to select a pre-defined configuration level:

| Profile | Command | What It Installs |
|---|---|---|
| **Standard** *(Default)* | `bash install.sh` | Colors, fonts, icons, KWin blur, top panel, native dock, terminals, shell, Fastfetch |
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

- **Terminal Setup**: `bash terminal/setup.sh` (configure Konsole, Kitty, Ghostty, Alacritty)
- **Shell Setup**: `bash shell/setup.sh` (configure Zsh, Powerlevel10k, plugins, aliases)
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

This removes project-installed color schemes, terminal profiles, and shell additions, reverts your active theme to Breeze Dark, and offers to restore your pre-installation configuration from backup.

### Restoring from Backup

```bash
bash restore.sh
```

Presents an interactive menu of timestamped backups in `~/aether-backups/`. You can restore your entire pre-Aether desktop or selectively restore specific components (e.g., panels only, terminals only, shell only).

### Resetting an Individual Component

```bash
bash scripts/utilities/reset-component.sh <component>
```
Available targets: `colors`, `fonts`, `icons`, `cursor`, `panel`, `dock`, `kwin`, `konsole`, `kitty`, `ghostty`, `alacritty`, `zsh`, `tmux`, `fastfetch`, `gtk`.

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
│   ├── terminal-phase-todo.md  # Terminal phase audit and detailed implementation roadmap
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
├── screenshots/                # Desktop preview screenshots
│   └── terminal/               # Terminal screenshot gallery & capture specs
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
