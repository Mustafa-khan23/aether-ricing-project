# Terminal Configuration

## Konsole

The Aether rice includes a custom Konsole profile and color scheme.

### Files

| File | Purpose |
|---|---|
| `konsole/AetherDark.colorscheme` | Terminal colors matching Aether palette |
| `konsole/Aether.profile` | Konsole profile with proper font, spacing, margins |

### Installation

These files are installed by the main `install.sh` to:
- `~/.local/share/konsole/AetherDark.colorscheme`
- `~/.local/share/konsole/Aether.profile`

### Color Mapping

| Terminal Color | Aether Color | Hex |
|---|---|---|
| Background | bg-base | `#0C0F1C` |
| Foreground | text-primary | `#F5F8FF` |
| Red | negative | `#EB4048` |
| Green | positive | `#46C476` |
| Yellow / Amber | warning | `#FFAC2D` |
| Blue / Cyan | accent | `#00D4FF` |
| Magenta | visited | `#9B7AD2` |
| Cyan | accent-glow | `#00B4DC` |

### Profile Settings

- **Font**: JetBrains Mono NL Nerd Font, 12pt
- **Line spacing**: 2px
- **Margins**: 12px
- **Cursor**: I-beam, blinking, animated
- **Scrollbar**: Right side, unlimited history
- **Shell**: `/usr/bin/zsh`

## Kitty

> ⚠️ **Kitty configuration is NOT modified by this project.**

A placeholder directory exists at `kitty/` for future use if you want to manage Kitty configuration here.

## Alacritty

Your system uses Alacritty as the default terminal. The Aether project does not modify Alacritty configuration, but you can adapt the color values from `docs/theme-spec.md` to your Alacritty config.
