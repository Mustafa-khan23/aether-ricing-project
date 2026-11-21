# Terminal Screenshot Gallery & Capture Specifications

This directory stores official screenshot assets for each supported terminal emulator in the Aether Ricing Project.

---

## Screenshot Capture Specifications

To maintain a consistent, modern visual standard across GitHub documentation:

| Emulator | Target File | Suggested Resolution | Contents / Displayed State |
|---|---|---|---|
| **Konsole** | `konsole.png` | 1200 × 750 px | Fastfetch system summary + Powerlevel10k prompt + translucent blur |
| **Kitty** | `kitty.png` | 1200 × 750 px | Powerline tabs + `eza -la --icons` directory tree + background blur |
| **Ghostty** | `ghostty.png` | 1200 × 750 px | Cyan bar cursor + `btop` resource monitor (Aether theme) |
| **Alacritty** | `alacritty.png` | 1200 × 750 px | Tmux session with Aether cyan status line + git status in prompt |

---

## Capture Checklist (TODO)

- [ ] **Konsole**: Launch with `AetherDarkBlur.colorscheme` and `Aether.profile`, run `fastfetch`, capture window with shadow.
- [ ] **Kitty**: Launch with `kitty.conf` and `aether-theme.conf`, create 2 tabs, run `ll`, capture window with shadow.
- [ ] **Ghostty**: Launch with `config` and `themes/aether`, run `btop`, capture window with shadow.
- [ ] **Alacritty**: Launch with `alacritty.toml` and `aether.toml` inside a `tmux` session, capture window with shadow.
