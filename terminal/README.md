# Terminal Configuration & Emulators

The Aether rice provides modular, professionally crafted configurations for four premier Linux terminal emulators:

1. **Konsole** (KDE Plasma Native)
2. **Kitty** (GPU-accelerated, tabs, image protocol)
3. **Ghostty** (Modern, fast, Wayland native)
4. **Alacritty** (Minimalist, lightweight GPU terminal)

Every terminal configuration shares the cohesive **Aether Dark Cyan Palette**, JetBrains Mono NL Nerd Font typography, and unified window margins.

---

## Automated Setup & Switcher

A dedicated setup script allows you to configure, theme, and switch terminal emulators at any time:

```bash
# Interactive wizard (detects installed emulators and prompts for options)
bash terminal/setup.sh

# Configure all detected/supported terminal emulators
bash terminal/setup.sh --all

# Configure a specific emulator with glassmorphic opacity (0.85 + blur)
bash terminal/setup.sh --kitty --opacity glass --default kitty

# Non-destructive preview
bash terminal/setup.sh --dry-run
```

---

## Color Palette Mapping

| Terminal Color | Semantic Token | Hex Value | Usage |
|---|---|---|---|
| **Background** | `--bg-base` | `#0C0F1C` | Deep navy base |
| **Foreground** | `--text-primary` | `#F5F8FF` | Crisp white text |
| **Cursor** | `--accent-primary` | `#00D4FF` | Blinking cyan cursor |
| **Selection Bg** | `--accent-deep` | `#144B82` | Deep blue selection |
| **Color 0 / 8** | Black / Bright Black | `#0A0D16` / `#182036` | Background overlays & borders |
| **Color 1 / 9** | Red / Bright Red | `#EB4048` / `#FF555C` | Error, negative indicators |
| **Color 2 / 10** | Green / Bright Green | `#46C476` / `#5ADC8C` | Success, git clean |
| **Color 3 / 11** | Yellow / Bright Yellow | `#FFAC2D` / `#FFC350` | Warning, git modified |
| **Color 4 / 12** | Blue / Bright Blue | `#00D4FF` / `#3CE6FF` | Primary cyan accents |
| **Color 5 / 13** | Magenta / Bright Magenta | `#9B7AD2` / `#B496E6` | Secondary purple accents |
| **Color 6 / 14** | Cyan / Bright Cyan | `#00B4DC` / `#28D2F5` | Accent glow |
| **Color 7 / 15** | White / Bright White | `#AFB6C8` / `#F5F8FF` | Muted white & primary text |

---

## 1. Konsole (KDE Native)

### Files
- Profile: `terminal/konsole/Aether.profile` -> `~/.local/share/konsole/Aether.profile`
- Solid Color Scheme: `terminal/konsole/AetherDark.colorscheme` -> `~/.local/share/konsole/AetherDark.colorscheme`
- Translucent & Blurred Color Scheme: `terminal/konsole/AetherDarkBlur.colorscheme` -> `~/.local/share/konsole/AetherDarkBlur.colorscheme`

### Manual Installation
```bash
cp terminal/konsole/*.colorscheme ~/.local/share/konsole/
cp terminal/konsole/Aether.profile ~/.local/share/konsole/
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile "Aether.profile"
```

---

## 2. Kitty

### Files
- Main Configuration: `terminal/kitty/kitty.conf` -> `~/.config/kitty/kitty.conf`
- Color Palette: `terminal/kitty/aether-theme.conf` -> `~/.config/kitty/aether-theme.conf`

### Specifications
- **Font**: JetBrains Mono NL Nerd Font (12pt)
- **Padding**: 12px window margins
- **Tabs**: Slanted powerline tab bar styled with Aether cyan highlights
- **Opacity**: 0.90 default with background blur enabled

### Manual Installation
```bash
mkdir -p ~/.config/kitty
cp terminal/kitty/* ~/.config/kitty/
```

---

## 3. Ghostty

### Files
- Main Configuration: `terminal/ghostty/config` -> `~/.config/ghostty/config`
- Theme Definition: `terminal/ghostty/themes/aether` -> `~/.config/ghostty/themes/aether`

### Specifications
- **Font**: JetBrains Mono NL Nerd Font (12pt)
- **Padding**: 12px horizontal and vertical padding
- **Cursor**: Blinking bar cursor in accent cyan
- **Opacity**: 0.90 default with background blur enabled

### Manual Installation
```bash
mkdir -p ~/.config/ghostty/themes
cp terminal/ghostty/config ~/.config/ghostty/config
cp terminal/ghostty/themes/aether ~/.config/ghostty/themes/aether
```

---

## 4. Alacritty

### Files
- Main Configuration: `terminal/alacritty/alacritty.toml` -> `~/.config/alacritty/alacritty.toml`
- Color Palette: `terminal/alacritty/aether.toml` -> `~/.config/alacritty/aether.toml`

### Specifications
- **Format**: Modern TOML (`alacritty.toml`)
- **Font**: JetBrains Mono NL Nerd Font (12pt)
- **Padding**: 12px dynamic padding
- **Cursor**: Blinking beam cursor in accent cyan

### Manual Installation
```bash
mkdir -p ~/.config/alacritty
cp terminal/alacritty/*.toml ~/.config/alacritty/
```

---

## Shell & CLI Ergonomics

To pair your terminal emulator with a matching shell and prompt experience:

```bash
# Configure Zsh, Powerlevel10k, plugins (autosuggestions, syntax highlighting, fzf)
bash shell/setup.sh
```
