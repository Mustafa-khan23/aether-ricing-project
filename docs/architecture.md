# Aether Ricing Project — Architecture & System Design

## Philosophy & Core Principles

**Aether Ricing Project** (created by **Mustafa Khan**) is designed as an engineered desktop dotfiles system, following strict software engineering principles:

1. **Non-Destructive by Default**: Never replace configuration files without an immediate, timestamped backup.
2. **User-Level First**: Only optional SDDM customization requires `sudo`. Everything else lives strictly inside the user's `$HOME`.
3. **Modularity & Independence**: Every component (colors, typography, panels, docks, terminal, shell) can be applied or reverted individually.
4. **Idempotence**: Running `install.sh`, `terminal/setup.sh`, or `update.sh` multiple times produces a clean, consistent state without duplicating panels, widgets, or config entries.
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
    A --> G[Terminal - terminal/setup.sh]
    A --> H[Shell - shell/setup.sh]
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

    G --> G1[Konsole Profile & Colorschemes]
    G --> G2[Kitty Config & Palette]
    G --> G3[Ghostty Config & Palette]
    G --> G4[Alacritty Config & Palette]

    H --> H1[Zsh Config & Bounded Additions]
    H --> H2[Powerlevel10k Prompt]
    H --> H3[Autosuggestions & Syntax Highlighting]
    H --> H4[Fastfetch, btop & Tmux Themes]

    J --> J1[Drop-in /etc/sddm.conf.d/10-aether-theme.conf]
```

---

## File Ownership & Placement

### User-Level Files (`~/.local/share/` and `~/.config/`)

| File | Destination | Purpose |
|---|---|---|
| `AetherDark.colors` | `~/.local/share/color-schemes/` | System color scheme |
| `Aether.profile` | `~/.local/share/konsole/` | Konsole terminal profile |
| `AetherDark.colorscheme` | `~/.local/share/konsole/` | Konsole solid palette |
| `AetherDarkBlur.colorscheme` | `~/.local/share/konsole/` | Konsole translucent/blurred palette |
| `kitty.conf` | `~/.config/kitty/` | Kitty terminal configuration |
| `aether-theme.conf` | `~/.config/kitty/` | Kitty terminal color palette |
| `config` | `~/.config/ghostty/` | Ghostty terminal configuration |
| `themes/aether` | `~/.config/ghostty/themes/` | Ghostty terminal color palette |
| `alacritty.toml` | `~/.config/alacritty/` | Alacritty terminal configuration |
| `aether.toml` | `~/.config/alacritty/` | Alacritty terminal color palette |
| `config.jsonc` | `~/.config/fastfetch/` | Fastfetch system summary layout |
| `aether.theme` | `~/.config/btop/themes/` | btop resource monitor theme |
| `tmux.conf` | `~/.tmux.conf` | Tmux status line & keybindings |
| `.p10k.zsh` | `~/.p10k.zsh` | Curated Powerlevel10k prompt configuration |
| `aether.zsh` | Sourced into `~/.zshrc` | Dynamic aliases, fzf, and desktop helpers |
| `plugins.zsh` | Sourced into `~/.zshrc` | Zero-overhead native shell plugin loader |
| `gtk3-settings.ini` | `~/.config/gtk-3.0/settings.ini` | GTK3 appearance consistency |
| `gtk4-settings.ini` | `~/.config/gtk-4.0/settings.ini` | GTK4 appearance consistency |
| `kvantum.kvconfig` | `~/.config/Kvantum/` | Kvantum Qt theme engine setting |

### Configuration Modified via `kwriteconfig6`

| Config File | Keys Modified |
|---|---|
| `~/.config/kdeglobals` | `ColorScheme`, `font`, `smallestReadableFont`, `toolBarFont`, `menuFont`, `fixed`, `activeFont`, `Icons.Theme`, `TerminalApplication`, `TerminalService` |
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
│   ├── shell/                # .zshrc, .p10k.zsh, tmux.conf
│   ├── terminal/             # Konsole, Kitty, Ghostty, Alacritty
│   ├── fastfetch/            # Fastfetch configs
│   ├── btop/                 # btop configs
│   ├── kvantum/              # Kvantum settings
│   └── sddm/                 # SDDM configs (where readable)
└── latest -> 20261030_010000/ # Atomic symlink to most recent backup
```
