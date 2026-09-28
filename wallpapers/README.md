# Wallpaper Management

This directory organizes wallpapers for the three display contexts:

```
wallpapers/
├── desktop/       # Main desktop wallpaper
├── lockscreen/    # Lock screen wallpaper
└── sddm/         # SDDM login screen wallpaper
```

## Design Guidelines

All three wallpapers should:

1. **Share the same visual family** — same color temperature, similar mood
2. **Be dark-themed** — deep blues, blacks, subtle lighting
3. **Avoid busy patterns** — the UI sits on top of these
4. **Be high resolution** — at least 1920×1080

### Recommended approach

| Context | Treatment |
|---|---|
| Desktop | Full wallpaper, slightly darkened |
| Lockscreen | Same image, or a blurred/dimmer variant |
| SDDM | Most minimal variant (the login form sits on top) |

## Adding Wallpapers

1. Place your image in the appropriate subdirectory
2. For desktop: set via System Settings → Wallpaper, or run:
   ```bash
   bash scripts/theme/set-wallpaper.sh wallpapers/desktop/your-image.jpg
   ```
3. For lockscreen: update `kde/lockscreen/kscreenlockerrc`
4. For SDDM: re-run `sudo bash sddm/install.sh`

## Sources

Document the source/license of any wallpaper you add:

- **Example**: [Unsplash](https://unsplash.com) — free to use under Unsplash license
- Current wallpaper: `fabio-sasso-T_YG9paUo5I-unsplash.jpg` from Unsplash

## Generating Variants

To create a blurred lockscreen variant from your desktop wallpaper:

```bash
# Requires imagemagick
convert wallpapers/desktop/image.jpg -blur 0x8 -brightness-contrast -5x0 wallpapers/lockscreen/image.jpg
```
