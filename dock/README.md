# Aether Ricing Project — Dock Configuration

Aether offers two dock architectures for a clean, centered application dock:

1. **Native KDE Plasma 6 Floating Dock (Default & Recommended)**
   - Built into KDE Plasma 6 (no extra packages or AUR compilation required)
   - 100% Wayland-native, completely stable, zero memory leak issues
   - Dynamic monitor and resolution scaling
   - Floating centered layout with dodge-windows auto-hide behavior
   - Powered by KDE's native Icons-Only Task Manager

2. **Latte Dock / Latte Dock NG (Optional Alternative)**
   - For users who already run `latte-dock` or `latte-dock-ng`
   - Custom `Aether.layout.latte` layout
   - Configured dynamically without hard-coded display connectors or resolutions

---

## Design Specifications

```
                    ┌─────────────────────────────────────────┐
                    │  📁  🌐  💻  ⚙️  ···  🔵 🔵 🔵          │
                    └─────────────────────────────────────────┘
                               ↕ centered bottom dock
```

| Property | Value |
|---|---|
| Position | Bottom center |
| Alignment | Center |
| Visibility | Dodge active window (dodgewindows) |
| Layout Mode | Fit content (expands with open/pinned apps) |
| Floating | Enabled (subtle bottom gap with blur) |

---

## Default Launchers

- Dolphin (File Manager)
- Default Web Browser
- Konsole (Terminal)
- System Settings

---

## Usage

```bash
# Interactive setup (prompts for Native or Latte Dock)
bash dock/setup.sh

# Explicitly choose Native Plasma 6 Dock:
bash dock/setup.sh native

# Explicitly choose Latte Dock:
bash dock/setup.sh latte
```

## How to Customize

- **Native Dock**: Right-click the bottom dock → "Show Panel Configuration" to adjust icon size, floating behavior, or add/remove widgets.
- **Latte Dock**: Right-click the dock → "Edit Dock" to adjust magnification and theme parameters.
