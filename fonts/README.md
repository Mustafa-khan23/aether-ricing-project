# Font Management

## Required Fonts

The Aether rice uses two primary font families:

### UI Font: Inter
- **Package**: `inter-font` (Arch Linux official `[extra]` repository)
- **Usage**: All KDE UI elements, window titles, menus, SDDM
- **Weights used**: Regular (400), Medium (500), SemiBold (600)

### Monospace Font: JetBrains Mono NL Nerd Font
- **Package**: `ttf-jetbrains-mono-nerd` (Arch Linux official `[extra]` repository)
- **Usage**: Terminal (Konsole), code editors, fastfetch

### Fallback & Emoji: Noto Sans
- **Packages**: `noto-fonts`, `noto-fonts-emoji` (Arch Linux official `[extra]` repository)
- **Usage**: Universal glyph and emoji fallbacks

---

## Installation

Fonts can be installed via `pacman`:

```bash
sudo pacman -S --needed inter-font ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
```

After installation, refresh the font cache:

```bash
fc-cache -fv
```

To configure KDE Plasma typography automatically:

```bash
bash fonts/install.sh
```

---

## KDE Font Configuration Specifications

| Setting | Font Family | Size | Weight |
|---|---|---|---|
| General UI font | Inter | 10pt | Regular (400) |
| Small font | Inter | 8pt | Regular (400) |
| Toolbar font | Inter | 10pt | Medium (500) |
| Menu font | Inter | 10pt | Regular (400) |
| Window title font | Inter | 10pt | SemiBold (600) |
| Fixed-width font | JetBrainsMonoNL Nerd Font | 10pt | Regular (400) |
