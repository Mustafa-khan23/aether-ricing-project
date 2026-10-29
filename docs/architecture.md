# Aether Ricing Project — Architecture & System Design

## Philosophy & Core Principles

**Aether Ricing Project** (created by **Mustafa Khan**) is designed as an engineered desktop dotfiles system, following strict software engineering principles:

1. **Non-Destructive by Default**: Never replace configuration files without an immediate, timestamped backup.
2. **User-Level First**: Only optional SDDM customization requires `sudo`. Everything else lives strictly inside the user's `$HOME`.
3. **Modularity & Independence**: Every component (colors, typography, panels, docks, terminal, shell) can be applied or reverted individually.
4. **Idempotence**: Running `install.sh` or `update.sh` multiple times produces a clean, consistent state without duplicating panels, widgets, or config entries.
5. **Zero AUR Reliance for Core Rice**: The primary rice experience uses KDE Plasma 6's native floating panels and official Arch Linux packages. Unmaintained packages are never mandatory.

---

## Component Architecture

```mermaid
graph TD
    A[install.sh] --> B[backup.sh]
    A --> C[Package Manager - pacman]
    A --> D[KDE Styling]
    A --> E[Top Panel - panel/setup.sh]
    A --> F[Bottom Dock - dock/setup.sh]
    A --> G[Terminal - Konsole]
    A --> H[Shell - Zsh & Fastfetch]
    A --> I[GTK Consistency & Kvantum]
    A --> J[SDDM Theme - Optional Root]

    D --> D1[AetherDark Color Scheme]
    D --> D2[Inter UI & JetBrains Mono]
    D --> D3[Papirus-Dark Icons]
    D --> D4[KWin Blur & Effects]

    E --> E1[Plasma Scripting API]
    E --> E2[Universal Digital Clock]

    F --> F1[Native Plasma 6 Floating Dock - Default]
    F --> F2[Latte Dock Layout - Optional]

    J --> J1[Drop-in /etc/sddm.conf.d/10-aether-theme.conf]
```

---

## File Ownership & Placement

### User-Level Files (`~/.local/share/` and `~/.config/`)

| File | Destination | Purpose |
|---|---|---|
| `AetherDark.colors` | `~/.local/share/color-schemes/` | System color scheme |
| `Aether.profile` | `~/.local/share/konsole/` | Konsole terminal profile |
| `AetherDark.colorscheme` | `~/.local/share/konsole/` | Konsole terminal palette |
| `config.jsonc` | `~/.config/fastfetch/` | Fastfetch system summary layout |
| `aether.zsh` | Sourced into `~/.zshrc` | Dynamic aliases and desktop helpers |
| `gtk3-settings.ini` | `~/.config/gtk-3.0/settings.ini` | GTK3 appearance consistency |
| `gtk4-settings.ini` | `~/.config/gtk-4.0/settings.ini` | GTK4 appearance consistency |
| `kvantum.kvconfig` | `~/.config/Kvantum/` | Kvantum Qt theme engine setting |

### Configuration Modified via `kwriteconfig6`

| Config File | Keys Modified |
|---|---|
| `~/.config/kdeglobals` | `ColorScheme`, `font`, `smallestReadableFont`, `toolBarFont`, `menuFont`, `fixed`, `activeFont`, `Icons.Theme` |
| `~/.config/kwinrc` | `Plugins` (blur, magic lamp, translucency), `Compositing`, `Desktops` (4 workspaces) |
| `~/.config/kcminputrc` | `Mouse.cursorTheme` |
| `~/.config/konsolerc` | `Desktop Entry.DefaultProfile` |

### System-Level Files (SDDM Only, Requires `sudo`)

| File | Destination | Purpose |
|---|---|---|
| `theme/aether/*` | `/usr/share/sddm/themes/aether/` | Self-contained QML login theme |
| `10-aether-theme.conf` | `/etc/sddm.conf.d/` | Clean drop-in activation (does NOT touch `/etc/sddm.conf`) |

---

## Backup Architecture

Backups are stored in a dedicated, uninstaller-safe location:

```
~/aether-backups/
├── 20261030_010000/           # Timestamped backup directory
│   ├── manifest.txt          # Recorded metadata and file list
│   ├── kde/                  # KDE configuration files & applets
│   ├── dock/                 # Dock layouts & autostart files
│   ├── gtk/                  # GTK 3 & GTK 4 settings
│   ├── shell/                # .zshrc and .p10k.zsh
│   ├── terminal/             # Konsole profiles
│   ├── fastfetch/            # Fastfetch configs
│   ├── kvantum/              # Kvantum settings
│   └── sddm/                 # SDDM configs (where readable)
└── latest -> 20261030_010000/ # Atomic symlink to most recent backup
```
