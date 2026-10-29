# Terminal Configuration

## Konsole (KDE Terminal)

The Aether rice includes a custom Konsole profile and color scheme matching the deep-space palette.

### Files

| File | Destination | Purpose |
|---|---|---|
| `konsole/AetherDark.colorscheme` | `~/.local/share/konsole/` | Terminal colors matching Aether palette |
| `konsole/Aether.profile` | `~/.local/share/konsole/` | Konsole profile with font, spacing, and margins |

---

### Color Palette Mapping

| Terminal Color | Semantic Name | Hex Value |
|---|---|---|
| Background | Deep Navy (`bg-base`) | `#0C0F1C` |
| Foreground | White (`text-primary`) | `#F5F8FF` |
| Red | Error (`negative`) | `#EB4048` |
| Green | Success (`positive`) | `#46C476` |
| Yellow / Amber | Warning | `#FFAC2D` |
| Cyan / Blue | Primary Accent | `#00D4FF` |
| Magenta | Visited / Purple | `#9B7AD2` |
| Light Cyan | Accent Glow | `#00B4DC` |

---

### Profile Specifications

- **Font**: JetBrains Mono NL Nerd Font, 12pt
- **Line Spacing**: 2px
- **Terminal Margins**: 12px
- **Cursor**: I-beam, blinking, smooth animation
- **History**: Unlimited scrollback
- **Default Shell**: System default shell (`$SHELL` or `/usr/bin/zsh`)

---

## Other Terminal Emulators (Alacritty / Kitty / Ghostty)

Aether focuses on native KDE Plasma integration through Konsole. If you use a different terminal emulator, you can easily apply the color tokens documented in [`docs/theme-spec.md`](../docs/theme-spec.md) to your terminal's configuration file.
