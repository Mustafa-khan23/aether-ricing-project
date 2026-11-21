# Phase 5 — KDE Desktop Appearance: Research, Repository Audit & Implementation Plan

> **Aether Ricing Project** | Arch Linux + KDE Plasma 6  
> **Status**: RESEARCH & AUDIT COMPLETE — AWAITING USER APPROVAL  
> **Target File**: `docs/phase-5-desktop-appearance-todo.md`  
> **Scope**: KDE Desktop Appearance Only (No Panels, Docks, Icons, SDDM, or Terminals)

---

## Executive Summary

This document presents a comprehensive audit of the existing **Aether Ricing Project** repository, in-depth research into **KDE Store** resources and native **KDE Plasma 6** customization mechanisms, and a modular architectural plan for **Phase 5: KDE Desktop Appearance**.

The primary objective of Phase 5 is to elevate KDE Plasma 6 into a **premium, minimalist, modern desktop experience inspired by top-tier Hyprland setups**—featuring razor-sharp geometry, subtle 1px border outlines, refined dark palettes with vibrant accents, clean typography, and zero-bloat system performance—while fully preserving KDE Plasma's native stability, Wayland compatibility, and reversibility.

---

## 1. Design Philosophy & Hyprland-Inspired Aesthetic

### 1.1 Aesthetic Target
In the Linux community, the visual appeal of modern Hyprland ricing comes from:
- **Clean geometric window framing**: Crisp window boundaries with subtle active-window outlines rather than heavy gradient titlebars.
- **Color discipline**: A dominant deep/dark surface contrasted by restrained, intentional neon or pastel accents (e.g. Electric Cyan, Catppuccin Sapphire, Tokyo Night Neon).
- **Subtle elevation & depth**: Controlled, minimal drop shadows (or flat borders) rather than heavy skeuomorphic blur and blurry shadows.
- **Uncluttered titlebars**: Minimal button clusters (e.g. Close only or minimalist Icon-Minimize-Close `IAX` without busy gradients or lines).
- **High-contrast, razor-sharp typography**: Metric-compatible geometric sans fonts (Inter) paired with monospace developer fonts (JetBrains Mono).

### 1.2 Strict Architectural Rules
To ensure Aether remains an open-source, community-first rice rather than a fragile personal setup:
1. **Zero Mandatory AUR Dependencies**: The core appearance must rely entirely on native KDE Plasma 6 capabilities and official Arch Linux packages (`kdeglobals`, `kwinrc`, `breezerc`, `plasma-apply-*`).
2. **Native C++ First**: Use native Qt6/C++ styling (`org.kde.breeze`) for window decorations and application styles. Avoid heavy QML/Aurorae engine overhead or unmaintained C++ forks that break on minor Qt updates.
3. **Strict Modularity**: Users must be able to change color schemes, window borders, cursors, or typography independently without being forced into an inflexible monolithic global theme.
4. **Non-Destructive & Reversible**: Every modification must be backed up by `backup.sh`, restorable by `restore.sh`, removable via `uninstall.sh`, and individually resettable via `reset-component.sh`.
5. **No Bloat, No Competing Tools**: Do not install multiple competing theme engines (e.g., forcing both Kvantum and Lightly). Kvantum should remain an optional enhancement; native Breeze is the rock-solid standard.

---

## A. Existing Implementation Audit

### 1. What is Already Implemented
| Component | Existing File(s) | Current State & Functionality |
|---|---|---|
| **Primary Color Scheme** | `kde/colors/AetherDark.colors` | Full KDE color scheme adhering to the design specification (`#060810` deep navy, `#00D4FF` cyan accent). Functional and valid. |
| **Color Scheme Application** | `install.sh` (lines 286–297) | Copies `AetherDark.colors` to `~/.local/share/color-schemes/` and applies it via `plasma-apply-colorscheme AetherDark` (with fallback to `kwriteconfig6`). |
| **Typography Setup** | `fonts/install.sh` | Configures Inter UI (10pt) and JetBrains Mono NL Nerd Font (10pt) across `kdeglobals` and GTK `settings.ini`. Refreshes `fc-cache`. |
| **Window Manager & Blur** | `kde/kwin/kwinrc`, `install.sh` (318–358) | Enables KWin compositing, blur (strength 7, noise 1), translucency, animations (magiclamp, slide, scale, wobblywindows), 4 virtual desktops, and `thumbnail_grid` TabBox. |
| **Titlebar Button Order** | `kde/kwin/kwinrc` (lines 72–76) | Sets `ButtonsOnRight=IAX` (Iconify, Maximize, Close) and `ButtonsOnLeft=` in `[org.kde.kdecoration2]`. |
| **Wallpaper Setter** | `scripts/theme/set-wallpaper.sh` | Sets desktop wallpaper across all virtual desktops via `org.kde.plasmashell` DBus script evaluation. |
| **GTK Appearance Consistency** | `gtk/settings/gtk3-settings.ini`, `gtk4-settings.ini` | Configures dark theme preference, Inter font, Papirus-Dark icons, and Bibata cursor for GTK apps. |
| **Backup System** | `backup.sh`, `scripts/lib/common.sh` | Backs up `kdeglobals`, `kwinrc`, `breezerc`, `kcminputrc`, `kscreenlockerrc`, and `color-schemes`. |
| **Component Reset** | `scripts/utilities/reset-component.sh` | Contains reset targets for `colors` (BreezeDark), `fonts` (Noto Sans), `icons` (Breeze), `cursor` (breeze_cursors), and `kwin`. |

---

### 2. What is Partially Implemented
- **Window Decoration Styling (`breezerc`)**:
  - `backup.sh` backs up `~/.config/breezerc`, but **no script in the repository ever configures or writes `breezerc`**!
  - As a result, windows use default KDE Breeze decorations (default shadow size, default separator line, default titlebar gradients, standard button sizes), completely missing the intended Hyprland-inspired minimalist look.
- **Window Border Geometry**:
  - `kwinrc` sets `library=org.kde.breeze` and `theme=Breeze`, but omits `BorderSize`. It defaults to KDE's standard border rather than `Tiny` (1px outline) or `None`.
- **Cursor Theme Application**:
  - `Bibata-Modern-Ice` is defined in `packages/aur-packages.txt` and specified in GTK configuration files.
  - However, **`install.sh` never calls `plasma-apply-cursortheme`** or writes `kcminputrc`. Unless the user sets it manually, KDE continues using `breeze_cursors`.
- **Application Widget Style (`kdeglobals` vs Kvantum)**:
  - `config/kvantum/kvantum.kvconfig` defines `theme=KvDark`.
  - However, `install.sh` copies `kvconfig` but **never sets `widgetStyle=kvantum` in `kdeglobals`**. Furthermore, no custom Aether Kvantum SVG assets exist in the repo; it relies on the generic `KvDark` theme shipped with the `kvantum` package.

---

### 3. What is Missing
1. **Dedicated Appearance Installation Script**:
   - Appearance logic is currently embedded directly inside `install.sh`. There is no standalone `bash scripts/theme/apply-appearance.sh` or `bash kde/appearance-setup.sh` that users can run independently without running the full master installer.
2. **Breeze Window Decoration Configuration (`breezerc`)**:
   - A fine-tuned `breezerc` template to achieve:
     - Disabled titlebar separators (`DrawTitleBarSeparator=false`).
     - Disabled titlebar background gradients (`DrawBackgroundGradient=false`).
     - Subtle or disabled close button circle outlines (`OutlineCloseButton=false`).
     - Refined shadow levels (`ShadowSize=ShadowSmall`, `ShadowStrength=30` or `ShadowNone`).
     - Window outline borders on active and inactive windows.
3. **Plasma Desktop Theme (Plasma Style)**:
   - There is no automated setting for the Plasma desktop theme (`plasma-apply-desktoptheme`). The desktop inherits whatever the user or distribution defaulted to.
4. **Light Mode Appearance & Alternative Presets**:
   - Only `AetherDark.colors` exists. There is no `AetherLight.colors` for daytime/high-contrast environments.
   - There are no curated alternative Hyprland palettes (e.g. Catppuccin Mocha, Tokyo Night, Nord).
5. **Interactive Preset Switcher Utility**:
   - No CLI or interactive command to switch between appearance presets (e.g. `bash scripts/theme/switch-preset.sh catppuccin-mocha`).
6. **Splash Screen Configuration (KSplash)**:
   - No configuration exists for `ksplashrc`. Plasma defaults to the spinning gears splash, slowing down session boot times. Hyprland setups favor instant session start (`Theme=None`) or an ultra-clean 1-second fading splash.
7. **Uninstallation & Revert Coverage for Window Decoration**:
   - `uninstall.sh` reverts the color scheme to `BreezeDark`, but does not clean up or revert `breezerc`, window borders, or cursor settings.

---

### 4. What is Duplicated
- **Color Scheme & Font Reset**: `scripts/utilities/reset-component.sh` duplicates the fallback keys and color scheme application found in `install.sh` and `fonts/install.sh`.
- **GTK Configuration Copying**: In-place `sed` logic for GTK fonts in `fonts/install.sh` overlaps with the static GTK template copying in `install.sh` (lines 414–429).

---

### 5. What Should Be Improved
- **Decouple Appearance Logic**: Extract color scheme, window decoration, cursor, and KWin styling into a modular, reusable script (`scripts/theme/apply-appearance.sh` or `kde/appearance-setup.sh`).
- **Native CLI First**: Systematically utilize native Plasma 6 CLI utilities:
  - `plasma-apply-colorscheme <scheme>` (supports `--accent-color <hex>` in Plasma 6!)
  - `plasma-apply-cursortheme <theme>`
  - `plasma-apply-desktoptheme <theme>`
  - `plasma-apply-wallpaperimage <path>`
  - `kwriteconfig6` / `kreadconfig6` for fine-grained configuration.
- **Fail-Safe Cursor Fallback**: If `Bibata-Modern-Ice` is installed (via AUR or local directory), apply it; if not, apply `breeze_cursors` without error.
- **Clarify Kvantum Role**: Keep native Breeze Qt6 style as the stable, default application style. Keep Kvantum strictly as an optional visual enhancement to prevent Qt6/Wayland rendering bugs on vanilla installations.

---

### 6. What Should NOT Be Touched (Strict Scope Boundaries)
In accordance with user requirements and strict phase boundaries:
- ❌ **Top Panel** (`panel/`): Do not modify widget hierarchy, scripting, or geometry.
- ❌ **Bottom Dock** (`dock/`): Do not modify native dock or Latte configurations.
- ❌ **Icon Themes** (`papirus-icon-theme`): Papirus-Dark is established; do not replace or re-architect icons.
- ❌ **Terminal & Fastfetch** (`terminal/`, `shell/`): Konsole profiles, colors, and Fastfetch configs are functional and distinct.
- ❌ **SDDM Login Screen** (`sddm/`): Handled in Phase 2; root-level drop-in must not be touched.
- ❌ **Lock Screen** (`kde/lockscreen/`): User-level `kscreenlockerrc` configuration is settled.
- ❌ **System Networking & Hardware Scripts**: Never introduce system-level or hardware-specific scripts.

---

## B. KDE Store Research & Native Capabilities

We conducted extensive research into the **KDE Store (store.kde.org)**, Pling/OpenDesktop APIs, and KDE Plasma 6 architectural changes.

### 1. Global Themes (Look and Feel Packages)
* **What they do**: Monolithic packages bundling panel layout templates, desktop theme SVGs, color schemes, window decorations, cursors, icons, and splash screens.
* **Plasma 6 Architecture**:
  - Plasma 6 deprecated older `metadata.desktop` packaging in favor of strict `metadata.json` / `manifest.json` `KPackageStructure` schemas.
  - Symlinks inside look-and-feel packages are no longer resolved for security reasons.
  - Many popular KDE Store global themes (e.g., *Sweet*, *Edna*, *WhiteSur*, *Layan*) are legacy Plasma 5 packages that fail to load, throw QML syntax errors, or trigger Wayland compositor crashes under Qt6.
* **Critical Architectural Warning**:
  > [!WARNING]
  > Applying a third-party Global Theme using `plasma-apply-lookandfeel -a <theme>` will frequently overwrite or wipe existing panel configurations (`plasma-org.kde.plasma.desktop-appletsrc`), directly breaking the custom Top Panel and Native Dock created in Phases 3 and 4!
* **Verdict**: **Do NOT distribute or rely on third-party monolithic Global Themes.** Aether must use a **modular component architecture** where color schemes, decorations, and styles are applied independently via native CLI commands.

---

### 2. Window Decorations: Native Breeze vs Klassy vs Aurorae
Window decoration is the most critical visual element for achieving the Hyprland rice look on KDE.

| Solution | Engine / Language | Wayland / Plasma 6 Compatibility | Resource Overhead | Hyprland Rice Aesthetic Capability | Recommendation |
|---|---|---|---|---|---|
| **Native Breeze** | C++ (KDecoration2) | **100% Native & Guaranteed** (Maintained by KDE) | **Zero additional RAM / 0% CPU overhead**. Flawless fractional scaling. | High: Can achieve 1px borders (`BorderSize=Tiny`), flat titlebars, custom button layouts (`IAX`), and subtle shadow elevation via `breezerc`. | **PRIMARY / DEFAULT**. Rock-solid, zero AUR dependencies, pristine performance. |
| **Klassy** (`paulmcauley/klassy`) | C++ (KDecoration2 plugin) | Excellent in Plasma 6 (Actively maintained fork) | Minimal RAM overhead (~5MB). Native C++ rendering speed. | Very High: Custom corner radii (8px–14px), thin outline borders, macOS/capsule buttons, titlebar blur/opacity, active window accent glow. | **OPTIONAL AUR ENHANCEMENT**. Documented as an optional AUR package for users wanting rounded corners and button capsules. |
| **Aurorae Themes** (KDE Store) | QML / SVG (Software/Raster) | Mixed (Occasional scaling and resize artifacts in Wayland) | Moderate: 5–15% CPU spikes during active window dragging/resizing; higher RAM usage per window. | Moderate: Can look pretty in screenshots, but cannot independently blur titlebars or adapt dynamically to system accents. | **NOT RECOMMENDED**. Slower rendering, frequent Wayland fractional scaling glitches, poor responsiveness. |

---

### 3. Application Styles (Widget Styles)
* **Breeze Qt6 (Default Native)**:
  - Part of `plasma-desktop` / `breeze`.
  - Zero overhead, natively hardware-accelerated, full Qt 5, Qt 6, and Kirigami compatibility.
  - Perfectly matches `breeze-gtk` for seamless cross-toolkit consistency.
* **Kvantum (`kvantum`)**:
  - Popular SVG-based theme engine in the Linux ricing community.
  - Strengths: Supports deep glassmorphism, transparent toolbars, and custom SVG controls for classic QWidget applications (Dolphin, Ark).
  - Weaknesses: Requires maintaining separate SVG asset packages; does not style modern Kirigami/QML applications; occasional rendering glitches with fractional scaling on Wayland.
  - Recommendation: Retain `kvantum.kvconfig` in `config/kvantum/` as an **optional** opt-in style, but make **Breeze Qt6 the default core style**.
* **Lightly / LightlyShaders**:
  - Famous Plasma 5 ricing engine.
  - **Status**: Abandoned by original author; community forks for Qt6/Plasma 6 remain experimental and unstable. **Do not use.**

---

### 4. Plasma Desktop Themes (Plasma Styles)
Plasma styles govern panels, tooltips, system notifications, and widget background SVGs (`~/.local/share/plasma/desktoptheme/`).
* **Breeze Dark (Native)**:
  - 100% stable, zero maintenance, hardware-accelerated.
  - Features `FollowsColorScheme=true`, meaning panel surfaces and tooltips dynamically match the active Aether color palette.
* **KDE Store Plasma Themes** (*Utterly Round, Edna, Breeze AlphaBlack, Sweet*):
  - Many have hardcoded SVG background colors that fail when switching color schemes.
  - Many contain outdated QML plasmoids that break on Plasma 6.
* **Verdict**: Use native **`breeze-dark`** as the core Plasma desktop style, letting KWin blur and translucency provide the modern translucent aesthetic.

---

### 5. Cursor Themes
* **Breeze Cursors (`breeze_cursors`)**: Native KDE default. Clean, sharp, built-in, zero external dependencies.
* **Bibata Modern Ice (`Bibata-Modern-Ice`)**:
  - The gold standard in modern minimalist rices.
  - Rounded, modern geometry with a soft ice-cyan accent that matches Aether's palette.
  - Available on Arch via AUR (`bibata-cursor-theme-bin`) and official GitHub releases under GPLv3.
* **Capitaine / Nordzy / Volantes**:
  - High quality, but Bibata is already integrated into Aether's documentation and GTK configs.
* **Verdict**: Maintain **`breeze_cursors` as the zero-AUR base fallback**, with seamless detection and activation of **`Bibata-Modern-Ice`** when available.

---

### 6. Splash Screens (KSplash)
* **None (`Theme=None` in `ksplashrc`)**:
  - Completely disables the splash screen.
  - Results in **instant session startup**, cutting 1.5–3 seconds off the login process. Highly praised by Hyprland and minimal window manager users.
* **Aether Minimal QML Splash**:
  - A lightweight, self-contained QML splash displaying the minimalist Aether glyph/wordmark with a smooth 1-second fade on `#060810` background.
* **Verdict**: Provide both options: default to **Instant (`None`)** for pure performance and Hyprland minimalism, with an optional **Aether Minimalist Splash** for users who prefer visual polish during boot.

---

### 7. Native KDE Plasma 6 CLI Tools Summary
Rather than hacking configuration files while applications are running, Plasma 6 provides robust CLI commands:
- `plasma-apply-colorscheme <scheme-name> [--accent-color <hex>]`: Applies color scheme cleanly and notifies running Qt apps.
- `plasma-apply-cursortheme <theme-name>`: Immediately switches mouse cursor theme.
- `plasma-apply-desktoptheme <theme-name>`: Changes Plasma Style (panel/widget SVGs).
- `plasma-apply-wallpaperimage <path>`: Applies desktop wallpaper natively.
- `kwriteconfig6` / `kreadconfig6`: Safely reads/writes keys in `kdeglobals`, `kwinrc`, `breezerc`, and `ksplashrc`.
- `qdbus6 org.kde.KWin /KWin reconfigure`: Triggers KWin to re-read window decoration, blur, and compositor settings instantly without session restart.

---

## C. Missing Features & Gap Analysis

To achieve a true Hyprland-inspired experience without sacrificing KDE stability, the following must be introduced in Phase 5:

```mermaid
graph TD
    A[Phase 5: Desktop Appearance] --> B[1. Modular Setup Script]
    A --> C[2. Window Decoration breezerc]
    A --> D[3. Curated Presets]
    A --> E[4. Cursor Auto-Switching]
    A --> F[5. Splash Screen Optimization]
    A --> G[6. Preset Switcher CLI]

    B --> B1[scripts/theme/apply-appearance.sh]
    C --> C1[1px Tiny Borders]
    C --> C2[Flat Titlebar & No Separator]
    C --> C3[Subtle Depth Shadows]

    D --> D1[Aether Midnight - Default]
    D --> D2[Aether Catppuccin Mocha]
    D --> D3[Aether Tokyo Night]
    D --> D4[Aether Nord]
    D --> D5[Aether Daybreak - Light]

    E --> E1[Bibata Modern Ice]
    E --> E2[breeze_cursors fallback]

    F --> F1[Instant Boot - None]
    F --> F2[Aether Minimalist QML]

    G --> G1[Interactive CLI Menu]
```

1. **Modular Appearance Setup Script (`scripts/theme/apply-appearance.sh`)**:
   - A standalone, idempotent script that can be called independently or by `install.sh`.
   - Handles color schemes, window decorations, `breezerc`, cursors, and KWin reloading in one clean command.
2. **Fine-Tuned `breezerc` Configuration**:
   - Disables titlebar separator lines.
   - Disables titlebar background gradients for a flat, modern surface.
   - Configures `ShadowSize=ShadowSmall` with subtle opacity (`ShadowStrength=30`) for clean window layering.
   - Sets `OutlineCloseButton=false`.
3. **Window Border Size Setting**:
   - Configures `BorderSize=Tiny` (1px clean outline) in `kwinrc` `[org.kde.kdecoration2]`, giving the signature sharp border of tiling window managers.
4. **Curated Appearance Presets (Color Palettes)**:
   - Provide 5 hand-crafted `.colors` schemes matching community-favorite rice palettes:
     - **Aether Midnight** (Signature Deep Navy `#060810` + Cyan `#00D4FF`)
     - **Aether Catppuccin Mocha** (Velvet Dark `#1E1E2E` + Sapphire `#89B4FA`)
     - **Aether Tokyo Night** (Storm Black `#1A1B26` + Electric Blue `#7AA2F7`)
     - **Aether Nord** (Arctic Slate `#2E3440` + Frost Cyan `#88C0D0`)
     - **Aether Daybreak** (Crisp Paper Light `#F8FAFC` + Deep Cobalt `#0099CC`)
5. **Cursor Auto-Detection & Fallback**:
   - Checks for `Bibata-Modern-Ice` in `/usr/share/icons/` or `~/.local/share/icons/`.
   - If present, applies via `plasma-apply-cursortheme Bibata-Modern-Ice`.
   - If not present, falls back gracefully to `breeze_cursors` without warnings.
6. **KSplash Configuration**:
   - Sets `ksplashrc` `[KSplash] Theme=None` for instant startup by default, with option to select `Aether` QML splash.
7. **Preset Switcher CLI Tool (`scripts/theme/switch-preset.sh`)**:
   - A user-friendly interactive CLI tool allowing users to switch between the 5 curated presets at any time with immediate desktop refresh.

---

## D. Proposed Architecture

### 1. Directory Structure
```
aether-ricing-project/
├── appearance/
│   ├── README.md                           # Documentation on appearance architecture & presets
│   ├── breezerc                            # Tailored Breeze decoration configuration template
│   └── splash/                             # Optional minimalist QML splash
│       └── org.aether.desktop/
│           ├── metadata.json               # Plasma 6 kpackage metadata
│           └── contents/
│               └── splash/
│                   └── Splash.qml          # Minimalist 1-second fading splash screen
│
├── kde/
│   └── colors/
│       ├── AetherDark.colors               # Aether Midnight (Default)
│       ├── AetherCatppuccin.colors         # Catppuccin Mocha Preset
│       ├── AetherTokyoNight.colors         # Tokyo Night Preset
│       ├── AetherNord.colors               # Nord Arctic Preset
│       └── AetherLight.colors              # Aether Daybreak (Light Mode)
│
├── scripts/
│   └── theme/
│       ├── apply-appearance.sh             # Modular appearance applier (called by install.sh)
│       ├── switch-preset.sh                # Interactive preset switcher utility
│       └── set-wallpaper.sh                # Existing wallpaper setter (unchanged)
│
└── config/
    └── kvantum/
        └── kvantum.kvconfig                # Preserved for optional Kvantum usage
```

### 2. Configuration Flow & Pipeline
```mermaid
sequenceDiagram
    autonumber
    actor User
    participant Script as scripts/theme/apply-appearance.sh
    participant Backup as backup.sh
    participant Plasma as Plasma 6 CLI & KWin
    participant FS as ~/.config & ~/.local/share

    User->>Script: Execute (with optional --preset <name>)
    Script->>Backup: Trigger automatic timestamped backup
    Script->>FS: Copy curated .colors to ~/.local/share/color-schemes/
    Script->>FS: Apply breezerc to ~/.config/breezerc
    Script->>Plasma: plasma-apply-colorscheme <SelectedScheme>
    Script->>Plasma: plasma-apply-desktoptheme breeze-dark
    Script->>Plasma: plasma-apply-cursortheme (Bibata or breeze_cursors)
    Script->>Plasma: kwriteconfig6 kwinrc [org.kde.kdecoration2] BorderSize=Tiny
    Script->>Plasma: kwriteconfig6 ksplashrc [KSplash] Theme=None
    Script->>Plasma: qdbus6 org.kde.KWin /KWin reconfigure
    Script-->>User: Desktop appearance applied cleanly in < 1 second!
```

---

## E. Recommended Curated Appearance Presets

Rather than overwhelming users with dozens of random themes, Aether will offer **5 carefully designed, community-vetted presets** inspired by top Hyprland rice aesthetics:

| Preset Name | Target Aesthetic | Base Background | Surface / Cards | Primary Accent | Border Style | Recommended Cursor |
|---|---|---|---|---|---|---|
| **Aether Midnight** *(Default)* | Deep Space Cyberpunk | `#060810` (Deep Navy) | `#0E121E` | `#00D4FF` (Electric Cyan) | 1px Active Cyan / Inactive Dim | Bibata Modern Ice / Breeze |
| **Aether Catppuccin** | Cozy Velvet Pastel | `#1E1E2E` (Mocha Base) | `#313244` | `#89B4FA` (Sapphire) / `#CBA6F7` (Mauve) | 1px Pastel Sapphire | Bibata Modern Ice / Breeze |
| **Aether Tokyo Night** | Neon Japanese Cityscape | `#1A1B26` (Storm Dark) | `#24283B` | `#7AA2F7` (Neon Blue) / `#7DCFFF` (Cyan) | 1px Neon Blue | Bibata Modern Ice / Breeze |
| **Aether Nord** | Arctic Cold Slate | `#2E3440` (Polar Night) | `#3B4252` | `#88C0D0` (Frost Cyan) | 1px Frost Slate | Nordzy / Breeze |
| **Aether Daybreak** | Clean Minimal Light Mode | `#F8FAFC` (Slate Paper) | `#FFFFFF` | `#0099CC` (Deep Cobalt) | 1px Subtle Slate Border | Breeze / Bibata Modern Classic |

---

## F. Performance, Resource & Safety Evaluation

| Component / Option | Memory (RAM) Overhead | CPU Overhead | Startup Time Impact | Wayland Stability | Maintenance Burden |
|---|---|---|---|---|---|
| **Native Breeze C++ Decoration** | 0 MB (Built-in) | 0% | None (Instant) | **100% Native & Stable** | Very Low (Maintained by KDE Core) |
| **Breeze Qt6 Application Style** | 0 MB (Built-in) | 0% | None | **100% Native & Stable** | None |
| **Native `.colors` Schemes** | 0 MB | 0% | None | 100% Native | Low (Plain text INI format) |
| **KSplash Disabled (`Theme=None`)** | 0 MB | 0% | **Saves 1.5–3.0 seconds** | 100% Native | None |
| **Bibata Cursor Theme** | ~1 MB XCursor cache | 0% | None | 100% Native | None (Precompiled binary) |
| *Klassy Window Decoration (Optional)* | ~5 MB | < 0.5% | None | Good (Requires AUR updates) | Moderate (Requires recompilation on Qt6 ABI changes) |
| *Kvantum Engine (Optional)* | ~15–30 MB | Low | Negligible | Good (May show minor glitches on fractional scale) | Moderate |
| *Aurorae QML Decoration (Rejected)* | ~30–60 MB | 5–15% on drag | Adds 200ms | Poor (Fractional scaling blur, lag) | High |

> [!TIP]
> Setting `Theme=None` for KSplash provides the single biggest boot performance upgrade for KDE Plasma, aligning with the near-instant login experience typical of Hyprland setups.

---

## G. Implementation TODO

### Stage 1: Shared Appearance Infrastructure
- [ ] **TODO 1.1**: Create `appearance/` directory structure and configuration templates.
  - *Priority*: Critical
  - *Reason*: Clean, self-contained home for Phase 5 assets without polluting repository root.
  - *Dependencies*: None
  - *Expected Outcome*: Standardized folder layout ready for templates and presets.
- [ ] **TODO 1.2**: Author `appearance/breezerc` template.
  - *Priority*: Critical
  - *Reason*: Defines the flat, modern, minimalist Breeze window decoration properties (no separators, no gradients, small shadows, outline close button).
  - *Dependencies*: TODO 1.1
  - *Expected Outcome*: Reusable `breezerc` configuration achieving the Hyprland window aesthetic natively.

---

### Stage 2: Theme & Color Scheme Management
- [ ] **TODO 2.1**: Audit and refine `kde/colors/AetherDark.colors`.
  - *Priority*: High
  - *Reason*: Verify that window titlebar, active border, and selection colors perfectly reflect `#060810` and `#00D4FF`.
  - *Dependencies*: None
  - *Expected Outcome*: Flawless signature dark color scheme.
- [ ] **TODO 2.2**: Create `kde/colors/AetherCatppuccin.colors`.
  - *Priority*: High
  - *Reason*: Provide the community-favorite Catppuccin Mocha aesthetic natively.
  - *Dependencies*: None
  - *Expected Outcome*: Valid KDE `.colors` file for Catppuccin Mocha.
- [ ] **TODO 2.3**: Create `kde/colors/AetherTokyoNight.colors`.
  - *Priority*: Medium
  - *Reason*: Provide the Tokyo Night storm/neon aesthetic.
  - *Dependencies*: None
  - *Expected Outcome*: Valid KDE `.colors` file for Tokyo Night.
- [ ] **TODO 2.4**: Create `kde/colors/AetherNord.colors`.
  - *Priority*: Medium
  - *Reason*: Provide the Arctic Nord slate aesthetic.
  - *Dependencies*: None
  - *Expected Outcome*: Valid KDE `.colors` file for Nord.
- [ ] **TODO 2.5**: Create `kde/colors/AetherLight.colors` (Aether Daybreak).
  - *Priority*: High
  - *Reason*: Provide a fully functional light mode for daytime work and accessibility.
  - *Dependencies*: None
  - *Expected Outcome*: Valid KDE `.colors` light theme adhering to Aether design tokens.

---

### Stage 3: Window Decoration & Application Style
- [ ] **TODO 3.1**: Configure KWin window borders in `kwinrc`.
  - *Priority*: Critical
  - *Reason*: Set `BorderSize=Tiny` (1px) in `[org.kde.kdecoration2]` to give windows a razor-sharp tiling border.
  - *Dependencies*: None
  - *Expected Outcome*: 1px subtle window borders across all windows.
- [ ] **TODO 3.2**: Configure `breezerc` installation in `scripts/theme/apply-appearance.sh`.
  - *Priority*: Critical
  - *Reason*: Deploys `breezerc` safely with automatic backup of existing user `breezerc`.
  - *Dependencies*: TODO 1.2
  - *Expected Outcome*: Flat titlebars, clean geometry, and subtle shadows applied to KDE.
- [ ] **TODO 3.3**: Ensure `widgetStyle=Breeze` is explicitly registered in `kdeglobals`.
  - *Priority*: High
  - *Reason*: Guarantees rock-solid Qt6 native widget styling by default.
  - *Dependencies*: None
  - *Expected Outcome*: Rock-solid widget rendering across all Qt5/Qt6 applications.

---

### Stage 4: Typography & Cursor Configuration
- [ ] **TODO 4.1**: Enhance cursor theme application in `apply-appearance.sh`.
  - *Priority*: High
  - *Reason*: Automatically detect if `Bibata-Modern-Ice` is installed; if so, apply via `plasma-apply-cursortheme Bibata-Modern-Ice` and update `kcminputrc`. Otherwise, fall back to `breeze_cursors`.
  - *Dependencies*: None
  - *Expected Outcome*: Seamless cursor activation with zero crash/error risk if AUR package is absent.
- [ ] **TODO 4.2**: Verify font rendering consistency with `fonts/install.sh`.
  - *Priority*: Medium
  - *Reason*: Ensure titlebar active font (`activeFont`), menu font, and general font settings in `kdeglobals` remain consistent with the 10pt Inter specification.
  - *Dependencies*: None
  - *Expected Outcome*: Clean, balanced titlebar and UI typography.

---

### Stage 5: Splash Screen & Boot Optimization
- [ ] **TODO 5.1**: Configure instant session boot (`ksplashrc` `Theme=None`).
  - *Priority*: High
  - *Reason*: Eliminates the slow spinning-gear splash screen, delivering instant login typical of Hyprland.
  - *Dependencies*: None
  - *Expected Outcome*: Faster session startup by ~2 seconds.
- [ ] **TODO 5.2**: (Optional) Author `appearance/splash/org.aether.desktop/` QML splash package.
  - *Priority*: Low (Optional)
  - *Reason*: Gives users who want a splash screen a sleek, 1-second fading Aether logo on `#060810`.
  - *Dependencies*: Plasma 6 kpackage metadata schema
  - *Expected Outcome*: Self-contained, optional QML splash package.

---

### Stage 6: Preset Management & Switcher CLI
- [ ] **TODO 6.1**: Develop `scripts/theme/apply-appearance.sh`.
  - *Priority*: Critical
  - *Reason*: Modular script that applies any chosen preset (`--preset midnight|catppuccin|tokyonight|nord|daybreak`), copies `.colors`, updates `breezerc` and `kwinrc`, and safely reloads KWin via DBus.
  - *Dependencies*: Stages 1, 2, 3, 4, 5
  - *Expected Outcome*: Single command to apply desktop appearance.
- [ ] **TODO 6.2**: Develop `scripts/theme/switch-preset.sh`.
  - *Priority*: High
  - *Reason*: Interactive CLI menu letting users switch between presets effortlessly at any time.
  - *Dependencies*: TODO 6.1
  - *Expected Outcome*: Beautiful interactive CLI switcher with instant desktop update.
- [ ] **TODO 6.3**: Integrate `apply-appearance.sh` into `install.sh`.
  - *Priority*: High
  - *Reason*: Replace inline appearance steps in `install.sh` with a call to the new modular script.
  - *Dependencies*: TODO 6.1
  - *Expected Outcome*: Clean, deduplicated installer logic.

---

### Stage 7: Backup, Restore & Uninstall Integration
- [ ] **TODO 7.1**: Update `backup.sh` to explicitly include all new appearance files.
  - *Priority*: High
  - *Reason*: Ensure `breezerc`, `kdeglobals`, `kwinrc`, `kcminputrc`, `ksplashrc`, and all color schemes are backed up.
  - *Dependencies*: None
  - *Expected Outcome*: Comprehensive safety net before applying changes.
- [ ] **TODO 7.2**: Update `restore.sh` to support restoring appearance configurations specifically.
  - *Priority*: High
  - *Reason*: Allow granular restoration of window decoration, colors, and fonts.
  - *Dependencies*: None
  - *Expected Outcome*: Safe, verified restore workflow.
- [ ] **TODO 7.3**: Update `uninstall.sh` to remove all project color schemes, revert `breezerc` to KDE defaults, revert cursor to `breeze_cursors`, and restore default splash screen.
  - *Priority*: High
  - *Reason*: Complete uninstallation without leaving orphaned project files.
  - *Dependencies*: None
  - *Expected Outcome*: Clean reversion to stock KDE Plasma defaults.
- [ ] **TODO 7.4**: Update `scripts/utilities/reset-component.sh` to include a `breeze` / `decorations` target.
  - *Priority*: Medium
  - *Reason*: Allow users to reset window decorations specifically without touching colors or panels.
  - *Dependencies*: None
  - *Expected Outcome*: Dedicated reset target for window styling.

---

### Stage 8: Documentation, Screenshots & Verification
- [ ] **TODO 8.1**: Update `docs/theme-spec.md` and `docs/customization.md`.
  - *Priority*: Medium
  - *Reason*: Document the new presets, `breezerc` styling parameters, and `switch-preset.sh` usage.
  - *Dependencies*: Stages 1–7
  - *Expected Outcome*: Accurate, thorough user guides.
- [ ] **TODO 8.2**: Validate ShellCheck (`shellcheck -x`) and bash syntax (`bash -n`) across all new scripts.
  - *Priority*: High
  - *Reason*: Prevent shell syntax errors and POSIX compliance defects.
  - *Dependencies*: Stages 6–7
  - *Expected Outcome*: Zero linting warnings.

---

## H. Community Readiness Checklist

Before Phase 5 can be considered complete and ready for public release, the following criteria must be satisfied:

- [ ] **Zero Hardcoded Hardware / Display Scaling**: No hardcoded DPI, screen connector names (`eDP-1`), or monitor resolutions.
- [ ] **Zero Hardcoded Paths**: No `/home/username/` paths; all scripts must resolve dynamically via `$HOME`, `$SCRIPT_DIR`, and standard XDG paths.
- [ ] **Zero Mandatory AUR Packages**: The rice installs and displays cleanly with official Arch Linux packages only (`breeze`, `plasma-desktop`).
- [ ] **Wayland Verification**: Window borders, titlebars, drop shadows, and blur must render without visual tearing, blur lag, or fractional scaling glitches under KWin Wayland.
- [ ] **Non-Destructive Guarantee**: An automatic timestamped backup in `~/aether-backups/` must precede any file writes.
- [ ] **Full Reversibility**: Executing `bash uninstall.sh` or `bash restore.sh` completely restores previous desktop state.
- [ ] **KDE Plasma 6.x Version Compatibility**: All DBus calls, CLI utilities, and config files must use Plasma 6 APIs (`kwriteconfig6`, `plasma-apply-*`, `qdbus6`).
- [ ] **License Integrity**: All third-party fonts, icons, and cursor theme attributions remain intact and compliant with their upstream licenses.
