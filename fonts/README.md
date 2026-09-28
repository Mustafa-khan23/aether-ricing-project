# Font Management

## Required Fonts

The Aether rice uses two font families:

### UI Font: Inter
- **Package**: `ttf-inter` (official repos)
- **Usage**: All KDE UI elements, window titles, menus, SDDM
- **Weights needed**: Regular (400), Medium (500), SemiBold (600)

### Monospace Font: JetBrains Mono NL Nerd Font
- **Package**: `ttf-jetbrains-mono-nerd` (official repos)
- **Usage**: Terminal (Konsole), code editors, fastfetch
- **Already installed**: ✅ (detected on system)

### Fallback: Noto Sans
- **Package**: `noto-fonts` (official repos)
- **Usage**: Fallback for Inter, emoji via `noto-fonts-emoji`

## Installation

Fonts are installed via `install.sh` using pacman:

```bash
sudo pacman -S --needed ttf-inter ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
```

After installation, rebuild the font cache:

```bash
fc-cache -fv
```

## KDE Font Configuration

The install script sets these via `kwriteconfig6`:

| Setting | Font | Size |
|---|---|---|
| General font | Inter | 10 |
| Small font | Inter | 8 |
| Toolbar font | Inter Medium | 10 |
| Menu font | Inter | 10 |
| Window title font | Inter SemiBold | 10 |
| Fixed width font | JetBrains Mono NL Nerd Font | 10 |

## Custom Fonts

If you want to use custom/additional fonts:

1. Place `.ttf` or `.otf` files in `~/.local/share/fonts/`
2. Run `fc-cache -fv`
3. Update font names in the KDE settings via System Settings → Fonts
