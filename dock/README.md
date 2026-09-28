# Dock Configuration

The Aether dock uses **Latte Dock NG** (Plasma 6 fork) for a macOS-inspired application dock.

## Design

```
                    ┌─────────────────────────────────────────┐
                    │  📁  🌐  💻  📝  🎵  ···  🔵 🔵 🔵   │
                    └─────────────────────────────────────────┘
                              ↕ centered bottom dock
```

## Specifications

| Property | Value |
|---|---|
| Position | Bottom center |
| Icon size | 48px (rest), 64px (hover magnification) |
| Background | 65% opacity with 16px blur |
| Corner radius | 20px (integrated in Latte) |
| Visibility | Dodge active window |
| Indicators | Dots below running apps |

## Default Pinned Applications

1. Dolphin (File Manager)
2. Browser (Chrome / preferred)
3. Konsole (Terminal)
4. Kate (Text Editor)

## How to Customize

### Add/remove favorites
Right-click the dock → "Edit Dock" → drag apps in/out

### Change icon size
Right-click → Dock Settings → Appearance → Icon Size

### Change magnification
Right-click → Dock Settings → Appearance → Zoom on Hover

### Change visibility behavior
Right-click → Dock Settings → Behavior → Visibility

## Files

- `config/Aether.layout.latte` — Dock layout definition
- `setup.sh` — Installation and configuration script

## Important

- The dock is **separate** from the panel (panel is at the top)
- Latte Dock NG runs as its own process
- Autostart is configured automatically
- **Kitty configuration is NOT touched** by this setup
