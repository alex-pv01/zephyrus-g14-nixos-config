<h1 align="center">:large_blue_diamond: NixOS Config — ASUS Zephyrus G14 :large_blue_diamond:</h1>

<p align="center">
  <a href="https://nixos.org/"><img src="https://img.shields.io/badge/NixOS-26.05-informational.svg?style=for-the-badge&logo=nixos&color=F2CDCD&logoColor=D9E0EE&labelColor=302D41" alt="NixOS"></a>
  <a href="https://hyprland.org/"><img src="https://img.shields.io/badge/Hyprland-0.57-informational.svg?style=for-the-badge&logo=wayland&color=DDB6F2&logoColor=D9E0EE&labelColor=302D41" alt="Hyprland"></a>
  <a href="https://wiki.nixos.org/wiki/Flakes"><img src="https://img.shields.io/badge/Flakes-enabled-informational.svg?style=for-the-badge&logo=nixos&color=F5C2E7&logoColor=D9E0EE&labelColor=302D41" alt="Nix Flakes"></a>
</p>

NixOS flake configuration for the ASUS Zephyrus G14 with Home Manager, Hyprland, and Caelestia shell.

## Hardware

- **Laptop**: ASUS ROG Zephyrus G14 (2021, GA401QC)
- **GPU**: AMD iGPU + NVIDIA RTX 3050 (hybrid offload mode)
- **OS**: NixOS 26.05

## Components

| Component | Implementation |
|---|---|
| **Window Manager** | [Hyprland](https://hyprland.org/) (nixpkgs-unstable, Lua config) + [Caelestia Shell](https://github.com/caelestia-dots/shell) |
| **Terminal** | Alacritty |
| **Shell** | Bash + Starship |
| **Launcher** | Fuzzel |
| **Display Manager** | SDDM (Astronaut theme, pixel_sakura) |
| **Color Scheme** | [Catppuccin](https://catppuccin.com/) (dark: Mocha, light: Latte) via Caelestia |
| **GTK/Qt Theme** | Catppuccin Pink (dark: Mocha, light: Latte) |
| **Icons** | Papirus (Catppuccin folders) |
| **Cursors** | Catppuccin Mocha Pink / Bibata |
| **Fonts** | JetBrains Mono (Nerd Font), Noto Sans/Serif, Noto Color Emoji |
| **Browser** | Firefox |
| **Audio** | PipeWire + JACK |

## Repository Structure

```
.
├── flake.nix                           # Flake entry point
├── hosts/
│   └── zephyrus-g14/
│       ├── default.nix                 # System config (boot, locale, networking, users)
│       └── hardware-configuration.nix  # Auto-generated hardware config
├── modules/                            # NixOS system modules
│   ├── zephyrus-g14.nix               # AMD/NVIDIA hybrid GPU, asusctl, supergfxctl
│   ├── hyprland.nix                   # Hyprland compositor
│   ├── theme.nix                      # GTK/Qt/cursor theming
│   ├── fonts.nix                      # System fonts
│   ├── music.nix                      # JACK, PAM realtime limits for audio production
│   ├── gaming.nix                     # Steam, 32-bit graphics (not imported: Steam is uninstalled)
│   ├── proton.nix                     # ProtonVPN (loose reverse path for WireGuard)
│   ├── docker.nix                     # Docker daemon, alex in docker group
│   ├── nix-gc.nix                     # Weekly store GC + optimise, boot entry limit
│   ├── zram.nix                       # Compressed swap in RAM + VM tuning
│   └── ollama.nix                     # Local language models (CUDA), used by Zephy
└── home/                               # Home Manager modules
    ├── default.nix                    # Home entry point, XDG mime defaults, HiDPI (172 dpi)
    ├── shell/                         # Bash + Starship prompt
    ├── programs/
    │   ├── dev-tools.nix              # CLI tools, tmux, btop, uv, kaggle
    │   ├── alacritty.nix              # Terminal (256color, clipboard selection)
    │   ├── git.nix                    # Git config
    │   ├── creative.nix               # Blender, Krita, Inkscape, GIMP, OBS, mpv, imv
    │   ├── music.nix                  # Ardour, Reaper, LMMS, Audacity, MuseScore, Carla
    │   ├── office.nix                 # Obsidian, LibreOffice, spell-check (EN/ES/DA), TeX Live (full)
    │   ├── gaming.nix                 # Discord, Wine, MangoHud
    │   ├── media.nix                  # Spotify
    │   ├── ai.nix                     # Claude Code
    │   ├── zephy.nix                  # Zephy, the desktop character
    │   ├── proton.nix                 # ProtonVPN GUI
    │   ├── winapps.nix                # WinApps + FreeRDP (Windows apps as windows)
    │   ├── wayland.nix                # Wayland utils (grim, slurp, wl-clipboard, fuzzel)
    │   └── update-system.nix          # update-system command + weekly build-only timer
    └── hyprland/
        ├── default.nix                # Hyprland package + wiring for hyprland.lua
        ├── hyprland.lua               # Keybinds, appearance, animations, dwindle layout
        ├── caelestia.nix              # Caelestia shell + Catppuccin dark/light toggle
        └── caelestia-low-battery-border.patch  # Red frame outline at ≤10% battery

```

## Notable Details

- **Low-battery frame warning**: `home/hyprland/caelestia-low-battery-border.patch` adds a red outline to Caelestia's screen frame at or below 10% battery: pulsing while discharging, dim and steady while charging. It adds one QML component (`modules/drawers/BatteryBorderWarning.qml`) and a few lines in `ContentWindow.qml`, so it may need rebasing when `caelestia-shell` is updated; a configurable version is being proposed upstream. Restart the shell with `restart-caelestia`, which stops every running instance first (a leftover instance reserves its own frame and shifts windows inward).
- **Writable Caelestia settings**: `~/.config/caelestia/shell.json` is a real file rather than a store symlink, so Caelestia's settings page can save. On each activation the settings declared in `home/hyprland/caelestia.nix` are merged over it: declared keys win, anything changed in the settings page is kept.
- **Updates without surprises**: `update-system` (also run weekly by a user timer, on mains power only) updates `nixpkgs`, `home-manager` and `caelestia-shell` in `flake.lock` and builds the result without activating it. A notification says whether the update is ready to apply with `nixos-rebuild switch`; if the build fails, the previous `flake.lock` is restored. Pass input names to update others, e.g. `update-system nixpkgs-unstable`.
- **NVIDIA hybrid offload**: AMD iGPU drives the display, NVIDIA RTX 3050 available on demand via `nvidia-offload`. Fine-grained power management keeps the dGPU off when idle.
- **asusctl + supergfxctl**: Fan profiles and GPU mode switching for the Zephyrus G14.
- **btop with CUDA**: Built with `cudaSupport = true` to monitor RTX 3050 usage. Uses Caelestia color theme and shows GPU box by default.
- **Hyprland comes from `nixpkgs-unstable` with a Lua config**: Hyprland 0.57 removed the hyprlang format entirely and reads only `~/.config/hypr/hyprland.lua`; stable 26.05 is frozen on 0.55.x, the last line that still reads `hyprland.conf`. Unstable's build is on `cache.nixos.org`, so there is no local compile — unlike the hyprwm dev flake, which has no binary cache configured here and whose v0.56.2 tag does not build at all (its CMake wants `glaze 7...<8`, the nixpkgs it pins ships 8.0.0). The config is a plain Lua file, `home/hyprland/hyprland.lua`, which Home Manager appends to a small generated header (`configType = "lua"` + `extraConfig`) rather than Nix `settings`; check edits with `Hyprland --verify-config -c home/hyprland/hyprland.lua` before rebuilding. The system and Home Manager `package` must match. When the stable channel carries Hyprland >= 0.57 (NixOS 26.11), both can go back to plain `pkgs`.
- **Monitor layout lives outside the repo**: `nwg-displays` writes `~/.config/hypr/monitors.lua` (alongside the legacy `monitors.conf`) and `hyprland.lua` loads it with `pcall(require, "monitors")`, falling back to `preferred`/`auto` when it is missing.
- **Portals are owned by the NixOS module only**: `wayland.windowManager.hyprland.portalPackage = null`. With a portal set in Home Manager, `NIX_XDG_DESKTOP_PORTAL_DIR` pointed at the user profile, which holds only `hyprland.portal` — hiding the system's gtk portal, so the Settings (dark/light) and FileChooser portal interfaces never came up.
- **Release channel is pinned by hand**: `nixpkgs` tracks a named release branch (`nixos-26.05`). There is no "latest stable" alias in nixpkgs, and stable branches stop receiving security patches roughly a month after the next release ships — so this ref must be bumped manually every ~6 months. A dead branch makes `nix flake update` succeed while silently changing nothing.
- **vscode, claude-code and Hyprland come from `nixpkgs-unstable`**: A second nixpkgs input, imported once in `flake.nix` and passed to modules as `pkgs-unstable`, supplies only these. The 26.05 vscode builder deletes a bundled ripgrep at a path that moved in VS Code 1.122.0, so the stable package fails to build; unstable has the fix. `claude-code` releases far faster than the NixOS cycle (2.1.223 on stable vs 2.1.318 on unstable) and cannot self-update from a read-only store path.
- **Firmware updates**: `services.fwupd` enabled for LVFS firmware/BIOS updates. Nothing is flashed automatically — query with `fwupdmgr get-devices` / `get-updates`. ASUS has limited LVFS coverage for this model, so it may report little.
- **Caelestia shell**: Desktop shell with bar, drawers, sidebar, and notifications. Includes a `toggle-mode` script (`Super+Shift+D`, or `toggle-mode dark|light`) that switches, in one go, the Caelestia scheme (Catppuccin Mocha/Latte), the `color-scheme` setting that libadwaita apps and Firefox follow through the portal, the GTK3 theme (Catppuccin Mocha/Latte), the icon theme and the wallpaper. Caelestia's own GTK integration is off (`cli.settings.theme.enableGtk = false`): it forces `adw-gtk3` and writes colour overrides to `gtk.css` that running apps never reload. Firefox only follows if its theme is set to *System theme — auto*.
- **Audio production ready**: JACK enabled via PipeWire, PAM limits set for realtime scheduling (unlimited memlock, rtprio 99).
- **HiDPI**: Xft.dpi set to 172, cursor size 16.
- **nix-ld enabled**: For dynamically linked binaries from tools like `uv` (Python package manager).
- **ProtonVPN**: Firewall reverse path set to `loose` for WireGuard compatibility.
- **Docker**: Daemon enabled via `virtualisation.docker`; `alex` added to the `docker` group for rootless CLI use.
- **Screenshots**: `Print` for region select (via grim + slurp), `Shift+Print` for full screen — both copy to clipboard.
- **Alacritty as default terminal**: Set via `xdg-terminals.list` so Nautilus and other apps open it.
- **Spell-check**: Hunspell dictionaries for English, Spanish, and Danish.
- **LaTeX**: Full TeX Live distribution (`texlive.combined.scheme-full`) provides `latexmk`, `pdflatex`, BibTeX, etc. for the VS Code LaTeX Workshop extension.

## Usage

> **Warning**: This config contains hardware-specific settings for the ASUS Zephyrus G14. Adapt the files below for your machine.

### Fresh Install

1. Install NixOS with flakes enabled.
2. Clone this repo:
   ```bash
   git clone https://github.com/YOUR_USER/nixos-config ~/nixos-config
   ```
3. Replace `hardware-configuration.nix` with the one generated for your machine:
   ```bash
   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/hosts/zephyrus-g14/
   ```
4. Update GPU PCI bus IDs in `modules/zephyrus-g14.nix` if they differ:
   ```bash
   lspci | grep -E "VGA|3D"
   ```
5. Build and switch:
   ```bash
   sudo nixos-rebuild switch --flake ~/nixos-config
   ```

### Updating

```bash
cd ~/nixos-config
# Update inputs by name. A bare `nix flake update` also moves caelestia-shell and
# winapps, which track their default branches and are better bumped deliberately.
nix flake update nixpkgs home-manager nixpkgs-unstable
nix flake check
sudo nixos-rebuild switch --flake .
```

- **Zephy**: A desktop character (a potato) that walks along the bottom of the screen, started with the Hyprland session. Its flake has no remote yet, so the `zephy` input points at the local checkout, `git+file:///home/alex/Projectes/zephy` — the one machine-specific path in this repository. The lock file pins a commit: after committing changes to Zephy, run `nix flake update zephy` before rebuilding. It talks through the `claude` CLI from `ai.nix`; its persona and settings live in `~/.config/zephy/` (or its settings window, `Super + Alt + Z`), its memory in `~/.local/share/zephy/`. It can instead use a local model, and can glance at the screen to measure how time is spent; both need the Ollama service from `modules/ollama.nix` and a model pulled once with `ollama pull qwen3-vl:4b`.

## Keybindings

| Key | Action |
|---|---|
| `Super + Return` | Open terminal |
| `Super + D` | App launcher (Fuzzel) |
| `Super + Q` | Kill active window |
| `Super + B` | Open Firefox |
| `Super + E` | Yazi (terminal file manager) |
| `Super + Shift + E` | Nautilus (graphical file manager) |
| `Super + Shift + T` | Tmux session |
| `Super + Shift + D` | Toggle dark/light mode |
| `Super + N` | Toggle sidebar |
| `Super + F` | Fullscreen |
| `Super + V` | Toggle floating |
| `Super + S` | Scratchpad |
| `Super + L` | Lock session |
| `Super + Z` | Talk to Zephy |
| `Super + Shift + Z` | Hide / show Zephy |
| `Super + Alt + Z` | Zephy's settings window |
| `Super + Ctrl + Z` | Start (or resume) a pomodoro timer |
| `Super + Ctrl + Shift + Z` | Stop the pomodoro timer |
| `Super + 1-0` | Switch workspace |
| `Super + Shift + 1-0` | Move window to workspace |
| `Fn + F2` / `Fn + F3` | Keyboard backlight down / up |
| `Print` | Screenshot region to clipboard |
| `Shift + Print` | Screenshot full screen to clipboard |

## Acknowledgements

- [ryan4yin/nix-config](https://github.com/ryan4yin/nix-config) — Inspiration
- [NixOS & Nix Flakes Book](https://github.com/ryan4yin/nixos-and-flakes-book) — Learning resource
- [Caelestia](https://github.com/caelestia-dots/shell) — Desktop shell
- [Hyprland](https://hyprland.org/) — Wayland compositor
