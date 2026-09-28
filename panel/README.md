# Panel Configuration

The Aether panel is a **top panel** designed for a clean, information-dense layout.

## Layout

```
[🏛 Arch Launcher] [Window Title] ——————— [Workspace Pager] [System Tray] [Clock]
```

## Specifications

| Property | Value |
|---|---|
| Position | Top |
| Height | 32px |
| Visibility | Always visible |
| Alignment | Fill (full width) |
| Opacity | 75% with blur |

## Widgets (left to right)

1. **Application Launcher** (Kickoff) — Arch Linux icon
2. **Window Title** — Shows the active window name (optional widget)
3. **Panel Spacer** — Pushes remaining widgets right
4. **Virtual Desktop Pager** — Shows workspace numbers (I–IV)
5. **System Tray** — Network, Bluetooth, Audio, Battery, Notifications
6. **Digital Clock** — 24h format, short date

## How to Modify

### Change panel height
Edit `setup.sh` → change `topPanel.height = 32;`

### Add widgets
Add `topPanel.addWidget("org.kde.plasma.WIDGET_NAME");` in the script

### Change position
Edit `topPanel.location = "top";` → options: `"top"`, `"bottom"`, `"left"`, `"right"`

### Re-apply panel
```bash
bash panel/setup.sh
```

## Important Notes

- The panel is **separate** from the dock (Latte handles the dock)
- Panel uses Plasma's built-in scripting API (no external dependencies)
- The Arch logo icon requires `archlinux-logo` to be available in your icon theme (Papirus includes it)
