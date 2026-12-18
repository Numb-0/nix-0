# nix-0

![nix-0 logo](./docs/assets/nix-0.svg)

[![NixOS](https://img.shields.io/badge/NixOS-unstable-blue?logo=nixos)](https://nixos.org)
[![niri](https://img.shields.io/badge/WM-niri-orange)](https://github.com/YaLTeR/niri)
[![License](https://img.shields.io/github/license/Numb-0/nix-0)](LICENSE)

A minimal ***❄ NixOS configuration ❄*** using [**niri**](https://github.com/YaLTeR/niri) (a scrollable-tiling Wayland compositor) and [**Morph Shell**](https://github.com/Numb-0/morph-shell) (a Quickshell-based desktop shell), with colours generated from the wallpaper by [**Chromix**](https://github.com/Numb-0/chromix) (Material You themes via matugen).

![niri with Morph Shell's bar, dock and app launcher, and fastfetch, Neovim and btop in kitty](./docs/assets/screenshot-launcher.webp)

<details>
<summary>Theme picker</summary>

![Morph Shell's theme picker switching Chromix themes](./docs/assets/screenshot-themes.webp)

</details>

## 📁 Project Structure

```bash
nix-0/
├── flake.nix              # Main flake configuration
├── hosts/
│   ├── default/           # Shared host configuration
│   └── framework/         # Host-specific config (Framework laptop)
├── modules/
│   ├── core/              # Core system modules (packages, users)
│   ├── rice/              # Fonts and fontconfig defaults
│   └── graphics/          # GPU drivers (AMD, Nvidia, Intel)
├── config/                # Application configs
│   ├── chromix/           # Chromix themes, targets and custom templates
│   ├── wallpapers/        # Wallpapers (each one is a Chromix theme)
│   ├── niri/              # niri (idle and lock are morph-shell's) and window animation shaders
│   ├── hypr/              # Old Hyprland config, no longer imported
│   ├── fish/              # Fish shell
│   ├── kitty/             # Kitty terminal
│   ├── nvim/              # Neovim configuration
│   └── ...
├── scripts/               # Helper scripts
├── templates/             # Flake templates (Python venv, etc.)
└── docs/                  # Documentation
```

## 🚀 Installation

### 1. Clone the repository

Clone in the Home directory or else nvim configuration symlink will not work:

```bash
git clone https://github.com/Numb-0/nix-0.git ~/nix-0
```

### 2. Navigate to directory

```bash
cd ~/nix-0
```

### 3. Generate Hardware Config and replace it

```bash
nixos-generate-config --show-hardware-config > hosts/<hostname>/hardware.nix
```

### 4. Apply flake configuration

```bash
nixos-rebuild switch --flake .#<hostname> (if using the ssh flake add --remote-sudo )
```

### 5. Log in

The system logs in on tty1 by itself and fish starts `niri-session`; niri then locks the session with Morph Shell right away, so you land on its lock screen.

> [!TIP]
> Make sure you have NixOS installed and flakes enabled before proceeding. If you encounter any issues, refer to the NixOS documentation. 📚

## 🐚 Shell

The desktop shell is [Morph Shell](https://github.com/Numb-0/morph-shell), imported as a flake input and wired in through its two modules:

- **NixOS module** (`morph-shell.nixosModules.default` in `flake.nix`, enabled with `programs.morph-shell.enable` in `hosts/<hostname>/config.nix`) — installs the package, fonts, UPower and PipeWire.
- **Home Manager module** (`homeManagerModules.default`, added via `home-manager.sharedModules`, enabled in `hosts/<hostname>/home.nix`) — autostarts the shell with `graphical-session.target`.

Morph Shell is also the session's lock screen, idle daemon, notification daemon and polkit agent, so no hyprlock, hypridle, mako or polkit agent runs alongside it.

Shell panels are driven over IPC, e.g. `morph-shell ipc call launcher toggle`.

## 🎨 Theming

Colours come from [Chromix](https://github.com/Numb-0/chromix), imported as a flake input and enabled through its Home Manager module (`chromix.homeManagerModules.default`, configured in `config/chromix/default.nix`).

- **Every wallpaper is a theme**: each file in `config/wallpapers/` becomes a theme named after it (`gruv.png` → `gruv`). Drop in a new image and rebuild to get a new theme.
- **Seed colours**: all themes use the M3 *tonal-spot* variant and are told apart by their seed colour. A wallpaper seeds from its most dominant colour unless overridden in the `tuning` set (pick an index with `matugen image <file> --show-source-colors`).
- **Default**: `gruv` in dark mode.
- **Targets**: Morph Shell (colours, and the wallpaper it draws with a crossfade on every switch), Neovim (via `mini.base16`), GTK (`adw-gtk3` for GTK 3, libadwaita for GTK 4), Fish (custom template in `config/chromix/templates/fish.fish`, re-read on every prompt), VS Code, Chromium, Firefox and Thunderbird. niri draws no borders or focus ring, so it has no target.

Switch themes at runtime without rebuilding:

```bash
chromix list                 # declared themes, current one marked
chromix set forest dark      # switch theme (and optionally mode)
chromix mode toggle          # flip between dark and light
chromix wall <image>         # generate a theme from any image and switch to it
```

Fonts are set in `modules/rice/fonts.nix` (Roboto, Noto Serif, JetBrains Mono, Noto Color Emoji).

## ⌨️ Keybinds

<kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>/</kbd> shows all of them in niri's hotkey overlay.

### General

| Keys | Action |
| :--- | :--- |
| <kbd>Super</kbd> + <kbd>T</kbd> | Launch terminal |
| <kbd>Super</kbd> + <kbd>E</kbd> | Launch browser |
| <kbd>Super</kbd> + <kbd>Q</kbd> | Close focused window |
| <kbd>Super</kbd> + <kbd>M</kbd> | Exit niri |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>/</kbd> | Show hotkey overlay |

### Windows & Columns

| Keys | Action |
| :--- | :--- |
| <kbd>Super</kbd> + <kbd>Return</kbd> | Toggle fullscreen |
| <kbd>Super</kbd> + <kbd>W</kbd> | Toggle floating |
| <kbd>Super</kbd> + <kbd>F</kbd> | Maximize column |
| <kbd>Super</kbd> + <kbd>J</kbd> | Cycle column width (⅓, ½, ⅔) |
| <kbd>Super</kbd> + <kbd>-</kbd> / <kbd>=</kbd> | Shrink / grow column by 10% |
| <kbd>Super</kbd> + <kbd>[</kbd> / <kbd>]</kbd> | Pull window into, or push it out of, the column to the left / right |

### Focus & Move

| Keys | Action |
| :--- | :--- |
| <kbd>Super</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Focus column left / right |
| <kbd>Super</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | Focus window up / down, or the workspace above / below |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Move column left / right |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>↑</kbd> / <kbd>↓</kbd> | Move window up / down, or to the workspace above / below |
| <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Focus monitor left / right |
| <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>Shift</kbd> + <kbd>←</kbd> / <kbd>→</kbd> | Move column to monitor left / right |

### Morph Shell

| Keys | Action |
| :--- | :--- |
| <kbd>Super</kbd> + <kbd>A</kbd> | Toggle app launcher |
| <kbd>Super</kbd> + <kbd>V</kbd> | Toggle clipboard history |
| <kbd>Super</kbd> + <kbd>N</kbd> | Toggle notifications |
| <kbd>Super</kbd> + <kbd>C</kbd> | Toggle theme picker |
| <kbd>Super</kbd> + <kbd>Tab</kbd> | Toggle overview |
| <kbd>Super</kbd> + <kbd>Escape</kbd> | Toggle session menu |
| <kbd>Super</kbd> + <kbd>H</kbd> | Screenshot region |
| <kbd>Super</kbd> + <kbd>P</kbd> | Pick a colour |

### Workspaces

| Keys | Action |
| :--- | :--- |
| <kbd>Super</kbd> + <kbd>1–0</kbd> | Switch to workspace 1–10 |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>1–0</kbd> | Move column to workspace 1–10 |
| <kbd>Super</kbd> + <kbd>Scroll Up</kbd> / <kbd>Scroll Down</kbd> | Switch to the workspace above / below |
| <kbd>Super</kbd> + <kbd>Shift</kbd> + <kbd>Scroll Up</kbd> / <kbd>Scroll Down</kbd> | Focus column left / right |

### Media & Hardware

These also work on the lock screen, except media playback.

| Keys | Action |
| :--- | :--- |
| <kbd>XF86AudioRaiseVolume</kbd> | Volume up |
| <kbd>XF86AudioLowerVolume</kbd> | Volume down |
| <kbd>XF86AudioMute</kbd> | Toggle mute |
| <kbd>XF86MonBrightnessUp</kbd> | Brightness up |
| <kbd>XF86MonBrightnessDown</kbd> | Brightness down |
| <kbd>XF86AudioPlay</kbd> / <kbd>XF86AudioPause</kbd> | Play/Pause media |
| <kbd>XF86AudioNext</kbd> | Next track |
| <kbd>XF86AudioPrev</kbd> | Previous track |

## 🪟 Window Animations

Windows open and close with custom GLSL shaders from `config/niri/shaders/`. Pick one with `animationStyle` in `config/niri/default.nix`:

| Style | Effect |
| :--- | :--- |
| `morph` | Grows out of a blob of its own colour, like Morph Shell's panels |
| `liquid` (default) | Spreads out from its centre with a wobbling, lensing rim |
| `melt` | Pours down into place and drains out through its bottom edge |
| `glass` | Scales into focus while its colour channels converge |

Resizing has its own shader, and windows move with the M3 emphasized-decelerate curve.

## Credits

- [NixOS](https://nixos.org) - The declarative Linux distribution
- [niri](https://github.com/YaLTeR/niri) - Scrollable-tiling Wayland compositor
- [Chromix](https://github.com/Numb-0/chromix) - Wallpaper-driven theming, built on [matugen](https://github.com/InioX/matugen)
- [Home Manager](https://github.com/nix-community/home-manager) - User environment management
- [Morph Shell](https://github.com/Numb-0/morph-shell) - Desktop shell, built on [Quickshell](https://quickshell.org)
