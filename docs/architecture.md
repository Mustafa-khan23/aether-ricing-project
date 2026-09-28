# Aether — Architecture

## Project Philosophy

Aether is a **dotfiles project**, not a collection of random scripts. Every file has a purpose, and the entire system follows a single [design specification](theme-spec.md).

### Core Principles

1. **Non-destructive** — Backup before modifying, additive where possible
2. **User-level first** — Only SDDM requires root
3. **Modular** — Each component can be installed/removed independently
4. **Reproducible** — `install.sh` on a fresh Arch + KDE gives the same result
5. **Reversible** — `uninstall.sh` + `restore.sh` return to pre-Aether state

## Component Architecture

```mermaid
graph TD
    A[install.sh] --> B[Backup]
    A --> C[Packages]
    A --> D[KDE Config]
    A --> E[Panel]
    A --> F[Dock]
    A --> G[Terminal]
    A --> H[Shell]
    A --> I[GTK]
    A --> J[SDDM ⚠️ root]

    D --> D1[Colors - AetherDark]
    D --> D2[Fonts - Inter + JBMono]
    D --> D3[Icons - Papirus-Dark]
    D --> D4[Cursor - Bibata]
    D --> D5[KWin Effects]

    E --> E1[Top Panel via Plasma Script]
    F --> F1[Latte Dock NG - Bottom]

    G --> G1[Konsole Profile]
    G --> G2[Konsole Colors]

    H --> H1[zsh additions - sourced]
    H --> H2[fastfetch config]
```

## File Ownership

### User-level files (~/)

| File | Installed To | Component |
|---|---|---|
| `AetherDark.colors` | `~/.local/share/color-schemes/` | Color scheme |
| `Aether.profile` | `~/.local/share/konsole/` | Konsole profile |
| `AetherDark.colorscheme` | `~/.local/share/konsole/` | Konsole colors |
| `config.jsonc` | `~/.config/fastfetch/` | Fastfetch |
| `aether.zsh` | Sourced from `~/.zshrc` | Shell additions |
| `settings.ini` | `~/.config/gtk-{3,4}.0/` | GTK settings |

### Modified via kwriteconfig6

| Config File | Settings Modified |
|---|---|
| `~/.config/kdeglobals` | ColorScheme, fonts, icons |
| `~/.config/kwinrc` | Effects, blur, desktops, decorations |
| `~/.config/kcminputrc` | Cursor theme/size |
| `~/.config/konsolerc` | Default profile |

### Root-level files (SDDM only)

| File | Location | Purpose |
|---|---|---|
| `Main.qml` | `/usr/share/sddm/themes/aether/` | Login screen UI |
| `theme.conf` | `/usr/share/sddm/themes/aether/` | Theme config |
| `metadata.desktop` | `/usr/share/sddm/themes/aether/` | Theme metadata |
| `aether-theme.conf` | `/etc/sddm.conf.d/` | Active theme setting |

## Backup System

```
~/aether-backups/
├── 20240925_233000/     # Timestamped backup
│   ├── kde/             # All KDE config files
│   ├── latte/           # Latte Dock config
│   ├── gtk/             # GTK3/4 settings
│   ├── shell/           # .zshrc, .p10k.zsh
│   ├── terminal/        # Konsole profiles
│   ├── fastfetch/       # Fastfetch config
│   ├── sddm/           # SDDM config (user-readable)
│   └── kvantum/         # Kvantum config
├── 20240926_120000/     # Another backup
└── latest -> 20240926_120000/  # Symlink to latest
```

## Script Flow

### install.sh
1. Pre-flight checks (Arch? KDE? AUR helper?)
2. Show plan, ask for confirmation
3. Create backup via `backup.sh`
4. Install packages (pacman + AUR)
5. Apply color scheme
6. Set fonts, icons, cursor
7. Configure KWin effects
8. Create panel (interactive)
9. Configure dock (interactive)
10. Install Konsole theme
11. Install fastfetch config
12. Add shell source line (interactive)
13. Update GTK settings
14. Install SDDM (interactive, root)
15. Show summary

### uninstall.sh
1. Remove AetherDark color scheme file
2. Remove Konsole Aether files
3. Remove fastfetch config
4. Remove zshrc source line
5. Remove dock autostart
6. Offer backup restoration
7. Offer SDDM removal (root)
