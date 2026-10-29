# Aether Ricing Project — Design Specification

> A cohesive design system for a premium Arch KDE rice.
> Every component — panel, dock, SDDM, terminal, GTK, Qt — must follow this spec.

---

## 1. Color Palette

### Core Colors

| Token | Value (RGB) | Hex | Usage |
|---|---|---|---|
| `--bg-deep` | `6, 8, 16` | `#060810` | Deepest background (SDDM, lockscreen) |
| `--bg-base` | `10, 13, 22` | `#0A0D16` | Window/app background |
| `--bg-surface` | `14, 18, 30` | `#0E121E` | Cards, panels, elevated surfaces |
| `--bg-overlay` | `18, 22, 38` | `#121626` | Menus, dropdowns, tooltips |
| `--bg-raised` | `24, 32, 54` | `#182036` | Buttons, input fields, hover states |

### Text Colors

| Token | Value (RGB) | Hex | Usage |
|---|---|---|---|
| `--text-primary` | `245, 248, 255` | `#F5F8FF` | Primary text, headings |
| `--text-secondary` | `175, 182, 200` | `#AFB6C8` | Secondary text, labels |
| `--text-muted` | `120, 128, 150` | `#788096` | Disabled, placeholder text |

### Accent Colors

| Token | Value (RGB) | Hex | Usage |
|---|---|---|---|
| `--accent-primary` | `0, 212, 255` | `#00D4FF` | Primary accent — links, focus, active states |
| `--accent-glow` | `0, 180, 220` | `#00B4DC` | Hover states, subtle glow |
| `--accent-deep` | `20, 75, 130` | `#144B82` | Selection backgrounds |
| `--accent-subtle` | `0, 212, 255, 0.12` | — | Accent-tinted backgrounds |

### Semantic Colors

| Token | Value (RGB) | Hex | Usage |
|---|---|---|---|
| `--positive` | `70, 196, 118` | `#46C476` | Success, online, running |
| `--negative` | `235, 64, 72` | `#EB4048` | Error, critical, destructive |
| `--warning` | `255, 172, 45` | `#FFAC2D` | Warning, attention |
| `--info` | `0, 212, 255` | `#00D4FF` | Informational (same as accent) |
| `--visited` | `155, 122, 210` | `#9B7AD2` | Visited links |

### Border Colors

| Token | Value | Usage |
|---|---|---|
| `--border-subtle` | `rgba(255, 255, 255, 0.06)` | Default borders |
| `--border-normal` | `rgba(255, 255, 255, 0.10)` | Input borders, dividers |
| `--border-strong` | `rgba(255, 255, 255, 0.16)` | Focus borders |
| `--border-accent` | `rgba(0, 212, 255, 0.40)` | Active/focused input borders |

---

## 2. Typography

### Font Stack

| Usage | Font | Fallback |
|---|---|---|
| **UI / System** | Inter | Noto Sans, sans-serif |
| **Monospace** | JetBrains Mono NL Nerd Font | JetBrainsMono Nerd Font, monospace |
| **Headings** | Inter | Noto Sans, sans-serif |

### Font Sizes

| Token | Size | Usage |
|---|---|---|
| `--text-xs` | 10px | Badges, labels |
| `--text-sm` | 12px | Secondary text, captions |
| `--text-base` | 14px | Body text, UI elements |
| `--text-md` | 16px | Subheadings |
| `--text-lg` | 20px | Section headings |
| `--text-xl` | 24px | Page headings |
| `--text-2xl` | 32px | Display text |
| `--text-3xl` | 48px | Hero / clock |

### Font Weight

| Token | Weight | Usage |
|---|---|---|
| `--weight-normal` | 400 | Body text |
| `--weight-medium` | 500 | Labels, subtitles |
| `--weight-semibold` | 600 | Headings, emphasis |
| `--weight-bold` | 700 | Strong emphasis |

---

## 3. Spacing & Sizing

### Spacing Scale (4px base)

| Token | Value |
|---|---|
| `--space-1` | 4px |
| `--space-2` | 8px |
| `--space-3` | 12px |
| `--space-4` | 16px |
| `--space-5` | 20px |
| `--space-6` | 24px |
| `--space-8` | 32px |
| `--space-10` | 40px |
| `--space-12` | 48px |

### Panel / Dock Sizing

| Element | Height | Notes |
|---|---|---|
| **Top Panel** | 32px | Compact, information-dense |
| **Dock** | 56px icon + 12px padding | macOS-inspired bottom dock |
| **Panel Icon Size** | 18px | Consistent tray icons |
| **Dock Icon Size** | 48px (rest) / 64px (hover) | Magnification on hover |

---

## 4. Transparency & Blur

| Surface | Background | Blur |
|---|---|---|
| **Top Panel** | `rgba(10, 13, 22, 0.75)` | 12px |
| **Bottom Dock** | `rgba(10, 13, 22, 0.65)` | 16px |
| **Menus / Popups** | `rgba(14, 18, 30, 0.85)` | 10px |
| **Tooltips** | `rgba(10, 13, 24, 0.90)` | 8px |
| **Notifications** | `rgba(14, 18, 30, 0.88)` | 10px |

### KWin Blur Settings
- **Blur Strength**: 7 (preserved from current)
- **Noise Strength**: 1 (preserved from current)

---

## 5. Radius & Shadows

### Border Radius

| Token | Value | Usage |
|---|---|---|
| `--radius-sm` | 6px | Small buttons, tags |
| `--radius-md` | 10px | Inputs, cards |
| `--radius-lg` | 14px | Panels, popups |
| `--radius-xl` | 20px | Dock, large modals |
| `--radius-full` | 9999px | Pills, circles |

### Shadow Levels

| Level | Value | Usage |
|---|---|---|
| **Subtle** | `0 2px 8px rgba(0,0,0,0.20)` | Cards, surfaces |
| **Medium** | `0 4px 16px rgba(0,0,0,0.30)` | Panels, menus |
| **Strong** | `0 8px 32px rgba(0,0,0,0.45)` | Modals, popups |
| **Glow** | `0 0 20px rgba(0,212,255,0.15)` | Accent glow effects |

---

## 6. Animation

### Timing

| Token | Duration | Easing | Usage |
|---|---|---|---|
| `--anim-fast` | 120ms | ease-out | Hover states |
| `--anim-normal` | 200ms | ease-in-out | Toggle, expand |
| `--anim-smooth` | 300ms | cubic-bezier(0.4, 0, 0.2, 1) | Page transitions |
| `--anim-gentle` | 450ms | cubic-bezier(0.25, 0.1, 0.25, 1) | Dock magnification |

### KWin Animation Settings
- **Animation Speed**: Global speed factor 1.0 (default)
- **Desktop Switching**: Slide (300ms)
- **Window Open**: Scale (200ms)
- **Window Close**: Scale (150ms)
- **Minimize**: Magic Lamp (preserved)
- **Wobbly Windows**: Enabled (preserved, subtle)

---

## 7. Icon System

| Scope | Theme |
|---|---|
| **KDE / Qt** | Papirus-Dark (grey variant preserved) |
| **GTK** | Papirus-Dark (matching) |
| **Panel tray** | 18px, consistent with Papirus |

Icon selection philosophy: Papirus-Dark provides excellent coverage and a clean, flat aesthetic that aligns with the minimal-premium direction.

---

## 8. Cursor

| Property | Value |
|---|---|
| **Theme** | Bibata-Modern-Ice |
| **Size** | 24 |
| **Rationale** | Matches the cool-toned accent palette; more premium than default Breeze |

---

## 9. Wallpaper Language

- **Desktop**: Dark, abstract, depth-focused — deep blues/blacks with subtle cyan lighting
- **Lockscreen**: Same family, slightly blurred/dimmer
- **SDDM**: Same family, most minimal variant

All three should feel like different "views" of the same environment.

---

## 10. Design Principles

1. **Cohesion over customization** — Every element references this spec
2. **Subtlety over flash** — Transparency is gentle, not extreme
3. **Dark by conviction** — Deep navy-black, not grey-dark
4. **Cyan as a whisper** — Accent appears in focus states, active indicators, and key UI elements — never overwhelming
5. **Depth through layers** — Background → Surface → Overlay → Raised — each step slightly lighter
6. **Smooth interactions** — Everything animates, nothing teleports
7. **Arch identity** — Present in fastfetch, occasional references — never aggressive

---

## Naming Convention

This rice is called **Aether** — meaning the upper atmosphere, the substance filling space. Fitting for a futuristic, deep-space-inspired dark theme.
