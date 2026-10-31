# Aether Ricing Project — Terminal Phase Specification & Implementation Roadmap

> **Document Version**: 1.0.0  
> **Date**: 2026-10-30  
> **Author**: Mustafa Khan  
> **Status**: Planning & Architectural Audit (Phase 0 Complete — Pending User Review & Approval)  
> **Target Environment**: Arch Linux & verified derivatives (EndeavourOS, Manjaro, Artix) on KDE Plasma 6 (Wayland & X11)

---

## Table of Contents

1. [A. Existing Implementation](#a-existing-implementation)
2. [B. Missing Functionality](#b-missing-functionality)
3. [C. Issues and Technical Debt](#c-issues-and-technical-debt)
4. [D. Proposed Modular Architecture](#d-proposed-modular-architecture)
5. [E. Phased Implementation TODOs (Stages 1–9)](#e-phased-implementation-todos)
   - [Stage 1: Shared Terminal Infrastructure](#stage-1-shared-terminal-infrastructure)
   - [Stage 2: Zsh Installation & Configuration](#stage-2-zsh-installation--configuration)
   - [Stage 3: Powerlevel10k Integration](#stage-3-powerlevel10k-integration)
   - [Stage 4: Shell Plugins & Productivity Tools](#stage-4-shell-plugins--productivity-tools)
   - [Stage 5: Terminal Emulator Configurations (Konsole, Kitty, Ghostty, Alacritty)](#stage-5-terminal-emulator-configurations)
   - [Stage 6: Fonts, Opacity & Visual Customization](#stage-6-fonts-opacity--visual-customization)
   - [Stage 7: Optional Utilities & CLI Ergonomics](#stage-7-optional-utilities--cli-ergonomics)
   - [Stage 8: Backup, Restore & Uninstaller Integration](#stage-8-backup-restore--uninstaller-integration)
   - [Stage 9: Documentation, Validation & Testing](#stage-9-documentation-validation--testing)
6. [F. User Customization Experience](#f-user-customization-experience)
7. [G. Safety, Compatibility & Rollback Guarantees](#g-safety-compatibility--rollback-guarantees)
8. [H. File Modification & Creation Inventory](#h-file-modification--creation-inventory)
9. [I. Key Decisions Requiring Approval](#i-key-decisions-requiring-approval)

---

## A. Existing Implementation

An in-depth code and filesystem audit was conducted across the current repository (`main` commit `3963ff0`). The following terminal- and shell-related assets are currently present:

### 1. Terminal Emulator Configurations
- **Location**: `terminal/konsole/`
  - `terminal/konsole/AetherDark.colorscheme`: A complete 16-color ANSI palette + background (`#0C0F1C`), foreground (`#F5F8FF`), faint, and intense variants based on the Aether deep-space aesthetic (`#00D4FF` cyan accent, `#46C476` green, `#EB4048` red, `#FFAC2D` amber, `#9B7AD2` purple). Opacity is set to `1` (solid) and `Blur=false`.
  - `terminal/konsole/Aether.profile`: Konsole profile specifying `Font=JetBrainsMonoNL Nerd Font,12`, `TerminalMargin=12`, `CursorShape=1` (I-beam), `BlinkingCursorEnabled=true`, `AnimatingCursorEnabled=true`, `HistoryMode=2` (unlimited scrollback).
  - **Hardcoded Defect**: Line 11 specifies `Command=/usr/bin/zsh`.
- **Documentation**: `terminal/README.md` documents the Konsole palette and profile. Under Section *"Other Terminal Emulators (Alacritty / Kitty / Ghostty)"*, it notes that Aether focuses primarily on Konsole and instructs users to manually port colors from `docs/theme-spec.md`. No configuration files exist for Kitty, Ghostty, or Alacritty.

### 2. Shell Configuration
- **Location**: `shell/zsh/`
  - `shell/zsh/aether.zsh`: A 38-line standalone script intended to be sourced into the user's `~/.zshrc`.
  - Dynamically calculates repository root (`AETHER_ROOT_DIR`).
  - Sets maintenance aliases: `rice-update`, `rice-backup`, `rice-restore`.
  - Detects `eza` and sets aliases: `ll`, `lt`, `la`.
  - Sets system and desktop shortcuts: `sysinfo` (calls `fastfetch`), `reload-kwin`, `reload-plasma`.
  - Does **not** modify or create a complete `~/.zshrc`.

### 3. CLI System Information Fetch
- **Location**: `shell/fastfetch/`
  - `shell/fastfetch/config.jsonc`: A JSONC configuration for `fastfetch` with custom cyan Unicode bounding boxes, hardware specs (OS, Kernel, Packages, Shell, DE, WM, Term, CPU, GPU, Mem, Disk), and circular color chips.

### 4. Shared Script Library
- **Location**: `scripts/lib/common.sh`
  - Provides robust, reusable functions:
    - `info`, `ok`, `warn`, `err`, `section` for structured logging.
    - `ask_yes` for non-interactive or interactive confirmation prompts.
    - `run_cmd` and `safe_copy` supporting `--dry-run` (`DRY_RUN=1`).
    - `check_arch_linux`, `detect_plasma_version`, `detect_session_type`, `detect_aur_helper`.
    - `get_kwriteconfig` and `get_qdbus` for KDE Plasma 6 configuration.
    - `create_backup_session`, `backup_file`, `backup_dir`, `finalize_backup_session`.

### 5. Installation & Lifecycle Script Integration
- **`install.sh`**:
  - Flags: `--profile` (`minimal`, `standard`, `full`, `custom`), `--dry-run`, `--non-interactive`.
  - Terminal step (lines 371–377): copies `AetherDark.colorscheme` and `Aether.profile` to `~/.local/share/konsole/` and registers `DefaultProfile="Aether.profile"` in `~/.config/konsolerc`.
  - Fastfetch step (lines 380–384): copies `config.jsonc` to `~/.config/fastfetch/config.jsonc`.
  - Shell step (lines 387–413): checks if `~/.zshrc` exists. If present, appends `source "<path>/shell/zsh/aether.zsh"`. If absent, emits `info "~/.zshrc not found. Skipping shell additions."` and skips.
- **`backup.sh`**:
  - Backs up `$HOME/.zshrc` and `$HOME/.p10k.zsh` to `shell/`.
  - Backs up `$HOME/.config/konsolerc` and `$HOME/.local/share/konsole` to `terminal/`.
  - Backs up `$HOME/.config/fastfetch/config.jsonc` to `fastfetch/`.
- **`restore.sh`**:
  - Interactive scope menu supports Scope 4 (`Shell configuration (.zshrc, .p10k.zsh)`) and Scope 5 (`Terminal (Konsole)`).
- **`uninstall.sh`**:
  - Removes Konsole Aether profile and colorscheme from `~/.local/share/konsole/`.
  - Strips `aether.zsh` source lines from `~/.zshrc` using `sed`.
  - Removes `~/.config/fastfetch/config.jsonc` if it matches Aether signatures.
- **`update.sh`**:
  - Re-copies `AetherDark.colorscheme`, `Aether.profile`, and fastfetch `config.jsonc`.
- **`scripts/utilities/reset-component.sh`**:
  - Supports `konsole` (removes files) and `fastfetch`.

---

## B. Missing Functionality

To deliver the intended **Terminal Configuration Phase**, the following components are currently absent and must be developed:

### 1. Terminal Emulator Support
- **Kitty**:
  - No `kitty.conf` (window padding, font configuration, cursor, scrollback, keybindings, tab bar styling, blur/transparency).
  - No `aether.conf` color theme file.
  - No automated setup or switching script.
- **Ghostty**:
  - No `config` (font family, font size, padding, background opacity, background blur, cursor style, window decoration).
  - No `themes/aether` custom color theme file.
- **Alacritty**:
  - No `alacritty.toml` (window padding, fonts, opacity, cursor styling, keybindings).
  - No `aether.toml` color palette configuration.
- **Konsole (Refinements)**:
  - Background translucency and blur are currently disabled (`Blur=false`, `Opacity=1`).
  - No option for users to toggle opacity (e.g. 0.85 vs 1.0) or blur.

### 2. Shell Configuration & Plugins
- **Zsh Setup**:
  - No automated Zsh installation or verification.
  - No managed, non-destructive `.zshrc` template for users starting without an existing Zsh setup.
  - No prompt asking the user if they wish to change their default login shell via `chsh`.
- **Powerlevel10k**:
  - No `.p10k.zsh` file exists in the repository (despite being listed in backup/restore scripts).
  - No automated setup for Powerlevel10k (via official Arch package `zsh-theme-powerlevel10k` or Git fallback).
  - No pre-configured lean, prompt-matched Aether configuration (cyan prompts, git status, execution time, error indicators).
- **Shell Plugins**:
  - No configuration or loading logic for:
    - `zsh-autosuggestions`
    - `zsh-syntax-highlighting`
    - `zsh-completions`
    - `fzf` keybindings & fuzzy completion (`fzf --zsh` or key-bindings script).
  - Framework choice: Native package-based loading vs Oh My Zsh. (A lightweight, zero-bloat native loader using official Arch packages is recommended to avoid heavy external dependencies).

### 3. Productivity & CLI Utilities
- No package definitions, aliases, or configuration integration for:
  - `eza` (modern replacement for `ls` — currently aliased in `aether.zsh` but not in package list).
  - `bat` (syntax-highlighting replacement for `cat` with Aether theme integration).
  - `zoxide` (smart directory jumping replacement for `cd`).
  - `ripgrep` (`rg` — high-speed search).
  - `btop` (resource monitor with matching Aether color scheme).
  - `tmux` (terminal multiplexer with custom Aether status bar and keybindings).
  - `macchina` (alternative lightweight Rust system fetch).
  - Deprecated utility handling: explicitly document `neofetch` as deprecated upstream and recommend `fastfetch`.

### 4. Desktop & Dock Integration
- `dock/setup.sh` hardcodes `"applications:org.kde.konsole.desktop"`. If the user chooses Kitty, Ghostty, or Alacritty as their primary terminal emulator, the dock should reflect their chosen terminal.
- Default system terminal: Setting the preferred terminal in KDE Plasma via `kwriteconfig6 --file kdeglobals --group General --key TerminalApplication "<emulator>"`.

---

## C. Issues and Technical Debt

The repository audit identified several bugs, architectural gaps, and safety hazards:

| Hazard / Issue | Location | Impact | Severity |
|---|---|---|---|
| **Hardcoded Shell in Konsole Profile** | `terminal/konsole/Aether.profile:11` (`Command=/usr/bin/zsh`) | If Zsh is not installed, launching Konsole fails to start the session or crashes. | **CRITICAL** |
| **Silent Skip of Shell Configuration** | `install.sh:410` | If a user runs `install.sh` on a clean system without an existing `~/.zshrc`, shell additions are skipped silently rather than offering to initialize a clean Zsh environment. | **HIGH** |
| **Missing Package Dependencies** | `packages/official-packages.txt` | `zsh`, `eza`, `bat`, `zoxide`, `ripgrep`, `btop`, `tmux`, `fzf`, `zsh-autosuggestions`, `zsh-syntax-highlighting` are completely absent from the package manifest, despite being referenced in aliases. | **HIGH** |
| **Referenced Ghost Configuration** | `backup.sh:94`, `restore.sh:101`, `architecture.md:89` | References `.p10k.zsh` for backup/restore, but no `.p10k.zsh` template or asset exists in the repository. | **MEDIUM** |
| **Incomplete Backup Coverage** | `backup.sh` | Only backs up Konsole. Omits `~/.config/kitty`, `~/.config/ghostty`, `~/.config/alacritty`, `~/.tmux.conf`, and custom `$ZDOTDIR`. | **HIGH** |
| **Incomplete Restoration Coverage** | `restore.sh` | Restore scope 5 only restores Konsole; cannot restore Kitty, Ghostty, or Alacritty. | **HIGH** |
| **Incomplete Uninstallation & Reset** | `uninstall.sh`, `reset-component.sh` | Only purges Konsole files. Does not clean up Kitty, Ghostty, Alacritty, or shell plugin links. | **HIGH** |
| **Hardcoded Terminal in Native Dock** | `dock/setup.sh:83` | Always launches Konsole, ignoring user preferences for Kitty, Ghostty, or Alacritty. | **MEDIUM** |
| **Inconsistent Opacity & Blur Settings** | `terminal/konsole/AetherDark.colorscheme:93,97` | Opacity is hardcoded to 1 (solid) and Blur to false, conflicting with the rice's glassmorphism/blur theme specification. | **MEDIUM** |

---

## D. Proposed Modular Architecture

To avoid duplication, preserve repository modularity, and align with the existing project structure, the terminal phase will expand `terminal/` and `shell/` as follows:

```
aether-ricing-project/
├── terminal/
│   ├── README.md                          # Comprehensive terminal guide & manual instructions
│   ├── setup.sh                           # Standalone terminal setup & switcher script
│   ├── konsole/
│   │   ├── Aether.profile                 # Dynamically generated or fallback shell profile
│   │   ├── AetherDark.colorscheme         # Solid colorscheme
│   │   └── AetherDarkBlur.colorscheme     # Translucent/blurred colorscheme
│   ├── kitty/
│   │   ├── kitty.conf                     # Kitty configuration (fonts, padding, tabs, cursor)
│   │   └── aether-theme.conf              # Kitty color palette definition
│   ├── ghostty/
│   │   ├── config                         # Ghostty configuration
│   │   └── themes/
│   │       └── aether                     # Ghostty color theme
│   └── alacritty/
│       ├── alacritty.toml                 # Alacritty configuration (TOML format)
│       └── aether.toml                    # Alacritty color palette import
│
├── shell/
│   ├── setup.sh                           # Standalone shell & prompt setup script
│   ├── fastfetch/
│   │   └── config.jsonc                   # Existing fastfetch configuration
│   ├── zsh/
│   │   ├── aether.zsh                     # Aliases, rice commands, environment helpers
│   │   ├── plugins.zsh                    # Safe native plugin loader (syntax, autosuggest, fzf)
│   │   ├── .p10k.zsh                      # Curated Aether Powerlevel10k prompt configuration
│   │   └── zshrc.template                 # Clean base ~/.zshrc for users without existing zsh
│   └── tmux/
│       └── tmux.conf                      # Tmux config with Aether status bar & mouse support
│
├── packages/
│   ├── official-packages.txt              # Updated with official terminal packages
│   └── aur-packages.txt                   # Documented optional AUR packages (e.g. ghostty-bin)
│
├── scripts/
│   ├── lib/
│   │   └── common.sh                      # Reused for logging, prompts, dry-run, backups
│   └── utilities/
│       └── reset-component.sh             # Extended to reset terminal emulators & shell
│
├── install.sh                             # Orchestrates terminal & shell setup scripts
├── backup.sh                              # Extended to back up all 4 terminals + tmux + zsh
├── restore.sh                             # Extended with granular terminal restore options
├── uninstall.sh                           # Extended to revert all terminal & shell configurations
└── update.sh                              # Extended to pull & re-sync terminal dotfiles
```

### Architectural Principles:
1. **Separation of Concerns**: `terminal/setup.sh` handles terminal emulators; `shell/setup.sh` handles shells, prompts, and CLI tools. Both can be executed standalone or called from `install.sh`.
2. **Reuse Existing Libraries**: All scripts strictly source and utilize `scripts/lib/common.sh`.
3. **Safe Sourcing Over Destructive Overwriting**: For existing `~/.zshrc` files, modifications are strictly appended via comment markers (`# >>> Aether Shell Additions >>>` ... `# <<< Aether Shell Additions <<<`).
4. **Native Package Loading**: Shell plugins utilize Arch Linux official packages (`zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-theme-powerlevel10k`) sourced from `/usr/share/zsh/plugins/` and `/usr/share/zsh-theme-powerlevel10k/`, eliminating Git cloning overhead and security issues.

---

## E. Phased Implementation TODOs

### Stage 1: Shared Terminal Infrastructure

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **1.1** | Create terminal management orchestrator `terminal/setup.sh` | `terminal/setup.sh` | `scripts/lib/common.sh` | Standalone script allowing user to configure one or more terminal emulators (`--all`, `--konsole`, `--kitty`, `--ghostty`, `--alacritty`). | Unhandled CLI arguments; inconsistent flag parsing. | Test flag parser with `--help`, `--dry-run`, invalid arguments, and each terminal flag individually. |
| **1.2** | Add terminal emulator detection helpers to `scripts/lib/common.sh` | `scripts/lib/common.sh` | None | Functions `detect_installed_terminals`, `set_kde_default_terminal`, `get_active_terminal`. | Collisions with existing functions; non-zero exit codes. | Run in shell with various terminal emulators installed and uninstalled; verify return codes. |
| **1.3** | Fix hardcoded shell command in `Aether.profile` | `terminal/konsole/Aether.profile` | None | Set `Command=` to system default shell or `$SHELL`, or dynamically populate during installation. | Konsole failing to launch if default shell is non-standard. | Test launching Konsole with bash, zsh, and fish installed; verify correct shell initializes. |
| **1.4** | Add opacity-aware Konsole colorscheme variant | `terminal/konsole/AetherDarkBlur.colorscheme` | `docs/theme-spec.md` | Provides `Opacity=0.85` and `Blur=true` for users desiring translucent terminal glassmorphism. | Poor contrast on bright wallpapers without blur active. | Validate contrast against dark and light desktop backgrounds with KWin blur enabled. |

---

### Stage 2: Zsh Installation & Configuration

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **2.1** | Create shell setup orchestrator `shell/setup.sh` | `shell/setup.sh` | `scripts/lib/common.sh` | Interactive and non-interactive setup for Zsh, prompt, and plugins. | Running as root accidentally; executing destructive changes. | Test under `--dry-run`, non-interactive (`-y`), and interactive modes. |
| **2.2** | Provide safe base `zshrc.template` for new users | `shell/zsh/zshrc.template` | `shell/zsh/aether.zsh` | Clean, robust default `~/.zshrc` with history settings, completions, and Aether hooks for users without pre-existing `~/.zshrc`. | Overwriting existing user configurations. | Verify installer only deploys template if `~/.zshrc` does NOT exist; prompt user explicitly. |
| **2.3** | Implement non-destructive `~/.zshrc` block injector | `shell/setup.sh` | `scripts/lib/common.sh` | Injects/updates a clearly marked block `# >>> Aether Shell Additions >>>` in existing `~/.zshrc`. | Corrupted `~/.zshrc` if interrupted mid-write. | Test idempotency: run injector 5 times consecutively, ensure only single clean block exists. |
| **2.4** | Safe default shell change check (`chsh`) | `shell/setup.sh` | `zsh` package | Prompts user before running `chsh -s $(which zsh)`. Never executes silently or without user consent. | Authentication failure; breaking login if zsh path is invalid. | Verify check validates `/etc/shells` before prompting; verify behavior when declined. |

---

### Stage 3: Powerlevel10k Setup

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **3.1** | Create curated Aether Powerlevel10k theme configuration | `shell/zsh/.p10k.zsh` | `docs/theme-spec.md` | Tailored P10k configuration using `#00D4FF` cyan prompt, git status, background jobs, execution timing, and clean Unicode glyphs. | Missing Nerd Font glyphs causing broken visual icons. | Test rendering in all 4 terminal emulators with JetBrains Mono NL Nerd Font. |
| **3.2** | Implement dual P10k loading logic | `shell/zsh/plugins.zsh` | `zsh-theme-powerlevel10k` | Detects Arch package `/usr/share/zsh-theme-powerlevel10k/` first; offers git clone fallback to `~/.powerlevel10k` if package missing. | Incompatible P10k version if cloned manually. | Test on clean Arch system with official package and on non-packaged system via Git fallback. |
| **3.3** | Add Powerlevel10k instant prompt support | `shell/zsh/zshrc.template` | None | Configures `p10k-instant-prompt` at the very top of `~/.zshrc` for zero-latency terminal startup. | Console output before instant prompt breaking zsh initialization. | Benchmark terminal startup time (`time zsh -i -c exit`); ensure < 50ms startup latency. |

---

### Stage 4: Shell Plugins and Productivity Tools

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **4.1** | Create modular shell plugin loader | `shell/zsh/plugins.zsh` | Arch official packages | Dynamically loads `zsh-autosuggestions`, `zsh-syntax-highlighting`, and `zsh-completions` from `/usr/share/zsh/plugins/` if present. | Plugin missing causing shell error on startup. | Gracefully handle absent plugins without throwing syntax or file errors. |
| **4.2** | Configure `fzf` shell integration | `shell/zsh/aether.zsh` | `fzf` | Integrates `fzf --zsh` (or fallback keybindings) with custom Aether color matching (`--color=fg:#F5F8FF,bg:#0C0F1C,hl:#00D4FF...`). | Older `fzf` versions not supporting `--zsh` flag. | Check `fzf --version` dynamically; fall back to `/usr/share/fzf/key-bindings.zsh`. |
| **4.3** | Integrate `zoxide` directory jumper | `shell/zsh/aether.zsh` | `zoxide` | Evaluates `zoxide init zsh` if `command -v zoxide` succeeds; aliases `cd` to `z` (optional). | Alias conflict with built-in `cd`. | Keep `zoxide` as `z` and `zi`, preserving standard `cd` behavior unless explicitly opted-in. |
| **4.4** | Integrate `bat` with Aether syntax highlighting | `shell/zsh/aether.zsh` | `bat` | Aliases `cat` to `bat --paging=never` and sets `BAT_THEME` environment variable. | Breaking scripts expecting raw `cat` pipe output. | Test interactive vs piped usage (`bat` auto-disables formatting when piped; verify behavior). |

---

### Stage 5: Terminal Emulator Configuration

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **5.1** | Implement Kitty configuration & Aether theme | `terminal/kitty/kitty.conf`, `terminal/kitty/aether-theme.conf` | `docs/theme-spec.md` | Full Kitty configuration with JetBrains Mono Nerd Font, 12pt, 12px padding, tab styling, cursor blink, `#0C0F1C` background, `#00D4FF` accents. | Overwriting existing `~/.config/kitty/kitty.conf`. | Verify `safe_copy` and backup; test `include aether-theme.conf` modularity. |
| **5.2** | Implement Ghostty configuration & Aether theme | `terminal/ghostty/config`, `terminal/ghostty/themes/aether` | `docs/theme-spec.md` | Ghostty config with font settings, window padding, cursor, background opacity, and Aether theme file. | Ghostty configuration syntax changes across versions. | Validate against Ghostty 1.0+ configuration specification. |
| **5.3** | Implement Alacritty configuration & Aether theme | `terminal/alacritty/alacritty.toml`, `terminal/alacritty/aether.toml` | `docs/theme-spec.md` | Modern TOML-based Alacritty configuration with font metrics, padding, colors, and keybindings. | Legacy YAML vs modern TOML format incompatibilities. | Use modern TOML specification (`alacritty.toml`); verify with latest `alacritty` binary. |
| **5.4** | Add terminal emulator selection prompt to `install.sh` | `install.sh` | `terminal/setup.sh` | Custom profile and interactive install prompts user to pick which terminal(s) to install/configure. | Forcing uninstalled emulators on user. | Check `command -v` for each emulator before offering configuration, or offer to install packages. |
| **5.5** | Update dock launcher dynamically | `dock/setup.sh` | None | Pins the user's selected terminal emulator to the Plasma dock rather than hardcoded Konsole. | Missing desktop file resulting in broken dock launcher icon. | Verify `.desktop` file exists in `/usr/share/applications/` or `~/.local/share/applications/`. |

---

### Stage 6: Fonts, Icons and Visual Customization

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **6.1** | Verify Nerd Font ligature and glyph rendering | `fonts/install.sh`, `fonts/README.md` | `ttf-jetbrains-mono-nerd` | Document and verify glyph support for Powerlevel10k, eza, and fastfetch. | Ligature rendering bugs or misalignment in terminals. | Test font rendering in Konsole, Kitty, Ghostty, and Alacritty using a standard glyph test string. |
| **6.2** | Provide configurable opacity & blur settings | `terminal/setup.sh` | Terminal configs | Allow user to choose between `Solid (1.0)`, `Subtle Translucency (0.90)`, or `Glassmorphism (0.80 + Blur)`. | Blur unsupported on certain GPU/compositor configurations. | Verify fallback to solid opacity if compositor blur is unavailable. |
| **6.3** | Configure consistent cursor styles across emulators | All terminal configs | `docs/theme-spec.md` | Standardize on blinking I-beam or block cursor with cyan accent highlight across all 4 emulators. | Cursor shape incompatibility across terminals. | Verify cursor rendering and blinking in all 4 terminal emulators. |

---

### Stage 7: Optional Utilities

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **7.1** | Create Aether `tmux.conf` configuration | `shell/tmux/tmux.conf` | `tmux` | Status bar styled with `#0C0F1C` and `#00D4FF`, 256-color & truecolor support, mouse mode enabled, intuitive split keybindings. | Keybinding collision with user habits. | Keep prefix standard (`C-b`) while adding intuitive splits (`|` and `-`); test truecolor in all 4 emulators. |
| **7.2** | Configure `btop` theme | `shell/btop/aether.theme` | `btop` | Custom Aether color scheme for btop matching CPU/Mem gradients to Aether cyan/green/purple tokens. | btop configuration syntax errors. | Validate btop launches cleanly with custom theme. |
| **7.3** | Verify Fastfetch integration across all emulators | `shell/fastfetch/config.jsonc` | `fastfetch` | Fastfetch renders flawlessly with accurate terminal emulator name detection and aligned box glyphs. | Unicode border misalignment on non-monospace fonts. | Test fastfetch in Konsole, Kitty, Ghostty, and Alacritty. |
| **7.4** | Formalize deprecation of `neofetch` | `docs/troubleshooting.md`, `README.md` | None | Document that `neofetch` is dead upstream and `fastfetch` is the official high-performance successor. | User confusion if expecting neofetch. | Add shell alias `alias neofetch="fastfetch"` to `aether.zsh` for backwards compatibility. |

---

### Stage 8: Backup, Restore and Uninstall Integration

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **8.1** | Extend `backup.sh` for all terminal emulators | `backup.sh` | None | Backs up `~/.config/kitty`, `~/.config/ghostty`, `~/.config/alacritty`, `~/.tmux.conf`, and `~/.config/zsh` in addition to existing files. | Backup bloat if cache files are copied. | Exclude cache and socket files; test backup archive creation and verify manifest entries. |
| **8.2** | Extend `restore.sh` with granular terminal scope | `restore.sh` | `backup.sh` | Adds dedicated restore scopes for Kitty, Ghostty, Alacritty, and Tmux. | Overwriting active configs with older backups accidentally. | Verify confirmation prompts and dry-run preview before restoring files. |
| **8.3** | Extend `uninstall.sh` to remove all terminal rice artifacts | `uninstall.sh` | None | Cleanly removes Aether-specific Kitty, Ghostty, Alacritty, Tmux, and shell additions without touching personal dotfiles. | Removing non-Aether user configurations. | Validate file checksums or Aether signature headers before deletion. |
| **8.4** | Extend `reset-component.sh` | `scripts/utilities/reset-component.sh` | None | Supports `reset-component.sh kitty`, `ghostty`, `alacritty`, `zsh`, `tmux`. | Partial reset leaving broken state. | Test resetting each component individually and verify system reverts to defaults. |

---

### Stage 9: Documentation and Testing

| ID | Exact Task | Relevant File / Dir | Dependencies | Expected Result | Potential Risks | Testing Requirements |
|---|---|---|---|---|---|---|
| **9.1** | Update `terminal/README.md` | `terminal/README.md` | Stages 1–7 | Complete documentation for all 4 emulators, keyboard shortcuts, opacity toggles, and manual installation commands. | Outdated documentation. | Cross-check every documented command against actual script flags. |
| **9.2** | Update `docs/architecture.md` and `docs/installation.md` | `docs/architecture.md`, `docs/installation.md` | Stages 1–8 | Accurately document new terminal architecture, component tree, and install steps. | Inaccurate architectural diagrams. | Re-generate Mermaid diagrams reflecting new modular components. |
| **9.3** | End-to-end dry-run and live validation | All scripts | All stages | Complete test pass on clean Arch Linux VM / environment. | Unexpected script exit under `set -e`. | Execute full test matrix across bash, zsh, Wayland, and X11 sessions. |

---

## F. User Customization Experience

Aether is designed as an engineered open-source framework, **not** an opinionated, monolithic script that forces personal choices onto users. The terminal phase empowers users with granular, interactive choices:

### 1. Terminal Emulator Choice
Users can select one, multiple, or all supported emulators:
- **Konsole**: Native KDE Plasma experience, full Qt integration, low memory footprint.
- **Kitty**: GPU-accelerated, rich image protocol, powerful tabs/splits, extensive scriptability.
- **Ghostty**: Ultra-modern, GPU-accelerated, native Wayland rendering, pristine font rendering.
- **Alacritty**: Minimalist, high performance, zero-bloat GPU terminal.

### 2. Shell & Prompt Customization
- **Shell Preference**: Users are asked if they want to use Zsh or retain their current shell (Bash/Fish). Changing default shell via `chsh` requires explicit affirmative confirmation.
- **Prompt Choice**: Users choose between:
  1. *Aether Powerlevel10k* (full-featured, rich icons, git status, execution time).
  2. *Aether Minimal Zsh Prompt* (lightweight, zero-dependency 2-line prompt with git branch).
  3. *Keep Current Prompt* (only source Aether aliases and utilities).

### 3. Plugin & Utility Selection
In `custom` installation mode, users can selectively toggle:
- `[x] zsh-autosuggestions`
- `[x] zsh-syntax-highlighting`
- `[x] fzf` fuzzy completion & reverse history search
- `[x] eza` modern directory listing
- `[x] bat` syntax-highlighted file viewing
- `[x] zoxide` smart directory navigation
- `[x] btop` system monitor
- `[x] tmux` session management with Aether status bar

### 4. Visual Ergonomics: Opacity & Blur
Users can configure their desired visual style per terminal emulator:
- **Solid (100% opacity)**: Maximum contrast, best for sunlight / bright rooms.
- **Translucent (90% opacity)**: Subtle depth while maintaining high text legibility.
- **Glassmorphic (80–85% opacity + background blur)**: Matches KDE Plasma 6 blurred panel aesthetic.

---

## G. Safety, Compatibility & Rollback Guarantees

Every script implemented in this phase will strictly follow Aether's core safety guarantees:

1. **Pre-modification Backups**:
   - `backup.sh` executes automatically before any terminal or shell files are modified or written.
   - All backups are timestamped in `~/aether-backups/YYYYMMDD_HHMMSS/` with a descriptive `manifest.txt`.
2. **Idempotence**:
   - Running `install.sh`, `terminal/setup.sh`, or `shell/setup.sh` multiple times produces the exact same state without duplicate lines in `~/.zshrc`, redundant aliases, or corrupted config blocks.
3. **No Silent Overwrites**:
   - Existing configuration files (`~/.zshrc`, `~/.config/kitty/kitty.conf`, etc.) are never overwritten blindly.
   - If a file exists, Aether either appends a bounded block with unique delimiters or prompts the user with diff options.
4. **Distribution & Package Safety**:
   - Packages are installed strictly with `sudo pacman -S --needed --noconfirm`.
   - AUR packages are strictly optional; core functionality uses Arch Linux official repository packages (`[core]`, `[extra]`).
5. **Session Safety**:
   - Default login shell changes (`chsh`) are never executed automatically.
   - KWin and Plasma reload commands use official Plasma 6 mechanisms (`systemctl --user restart plasma-plasmashell.service` or DBus reconfiguration), never unsafe `killall` or `plasmashell --replace`.

---

## H. File Modification & Creation Inventory

The following table summarizes all files that will be created, modified, or preserved in future implementation stages:

### Files to be Created (New):
1. `terminal/setup.sh` — Modular installer and configurator for terminal emulators.
2. `terminal/konsole/AetherDarkBlur.colorscheme` — Translucent/blurred Konsole colorscheme variant.
3. `terminal/kitty/kitty.conf` — Kitty main configuration.
4. `terminal/kitty/aether-theme.conf` — Kitty color palette.
5. `terminal/ghostty/config` — Ghostty main configuration.
6. `terminal/ghostty/themes/aether` — Ghostty color palette.
7. `terminal/alacritty/alacritty.toml` — Alacritty main configuration.
8. `terminal/alacritty/aether.toml` — Alacritty color palette.
9. `shell/setup.sh` — Modular installer for shell, prompt, and plugins.
10. `shell/zsh/plugins.zsh` — Native Zsh plugin and completion loader.
11. `shell/zsh/.p10k.zsh` — Curated Aether Powerlevel10k theme configuration.
12. `shell/zsh/zshrc.template` — Clean base `~/.zshrc` for new installations.
13. `shell/tmux/tmux.conf` — Aether Tmux configuration.
14. `shell/btop/aether.theme` — Aether theme for `btop`.

### Files to be Modified:
1. `packages/official-packages.txt` — Add `zsh`, `zsh-completions`, `zsh-autosuggestions`, `zsh-syntax-highlighting`, `zsh-theme-powerlevel10k`, `fzf`, `eza`, `bat`, `zoxide`, `ripgrep`, `btop`, `tmux`, `kitty`, `alacritty`.
2. `packages/aur-packages.txt` — Add documented optional AUR entries (`ghostty-bin`, `macchina`).
3. `terminal/konsole/Aether.profile` — Remove hardcoded `Command=/usr/bin/zsh`.
4. `terminal/README.md` — Expand documentation to cover all 4 emulators and opacity options.
5. `shell/zsh/aether.zsh` — Add fzf, bat, zoxide, and tmux environment hooks.
6. `scripts/lib/common.sh` — Add terminal detection and default terminal helpers.
7. `dock/setup.sh` — Dynamically pin chosen terminal emulator.
8. `backup.sh` — Extend backup targets for all 4 emulators, tmux, and shell plugins.
9. `restore.sh` — Extend restoration scopes for all new components.
10. `uninstall.sh` — Add cleanup routines for all new terminal configs and plugins.
11. `update.sh` — Sync updates for all configured terminal dotfiles.
12. `scripts/utilities/reset-component.sh` — Add reset targets for kitty, ghostty, alacritty, zsh, tmux.
13. `install.sh` — Wire profile and custom menus to `terminal/setup.sh` and `shell/setup.sh`.
14. `docs/architecture.md` & `docs/installation.md` — Update architecture documentation.

### Files to be Preserved Without Changes:
- KDE color schemes (`kde/colors/AetherDark.colors`)
- KWin configuration (`kde/kwin/kwinrc`)
- GTK configurations (`gtk/settings/*`, `gtk/.gtkrc-2.0`)
- SDDM theme assets (`sddm/*`)
- Wallpapers (`wallpapers/*`)
- Top panel setup (`panel/*`)

---

## I. Key Decisions Requiring Approval

Before beginning implementation, please review and provide guidance on the following architectural decisions:

1. **Shell Plugin Management Strategy**:
   - *Option A (Recommended)*: **Native Arch Linux packages**. Fast, zero maintenance, loads directly from `/usr/share/zsh/plugins/` via `pacman`.
   - *Option B*: **Oh My Zsh integration**. Clones `~/.oh-my-zsh` and external git repos for plugins. Heavier, requires network during setup, but familiar to OMZ users.
   - *Option C*: **Hybrid**. Native package loading by default, with automatic fallback / support for users who already have Oh My Zsh installed.

2. **Ghostty Package Availability**:
   - Ghostty is in official Arch `[extra]` (`ghostty`), but some users or minimal mirrors may require AUR (`ghostty-bin`).
   - *Recommendation*: Check official repositories first via `pacman -Si ghostty`; fall back to AUR helper (`paru`/`yay`) if not found.

3. **Default Terminal Emulator Selection**:
   - When a user installs Aether with the `standard` profile, should **Konsole** remain the default terminal emulator (maximizing KDE Plasma integration), or should the installer prompt the user to choose their preferred default among the 4 supported emulators?
   - *Recommendation*: In `standard` profile, default to Konsole if running standard KDE, but prompt in interactive mode; in `custom` mode, present a multi-choice selector.

4. **Translucency / Blur Default**:
   - Should terminal emulators default to **Solid (1.0 opacity)** for guaranteed legibility across all monitors, or **Translucent (0.85 opacity + blur)** to match Aether's glassmorphism desktop aesthetic?
   - *Recommendation*: Provide a clear prompt during setup with a sensible default of `0.90` opacity with background blur enabled where supported.
