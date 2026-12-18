{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  wallpapers = pkgs.nixos-artwork.wallpapers;
  dconf = "${pkgs.dconf}/bin/dconf";

  # Switches everything that has a dark/light notion in one go:
  #   - caelestia scheme (shell, terminals, fuzzel, btop, ...)
  #   - color-scheme, read live by libadwaita apps and Firefox via the portal
  #   - GTK3 theme and icon theme
  #   - wallpaper
  # Usage: toggle-mode [dark|light]   (no argument: flip the current mode)
  toggle-mode = pkgs.writeShellScriptBin "toggle-mode" ''
    mode="''${1:-}"
    if [ -z "$mode" ]; then
      if [ "$(caelestia scheme get -m)" = "light" ]; then mode=dark; else mode=light; fi
    fi

    if [ "$mode" = "dark" ]; then
      flavour=mocha
      gtk_theme=catppuccin-mocha-pink-standard
      icon_theme=Papirus-Dark
      wallpaper=${wallpapers.catppuccin-mocha.gnomeFilePath}
    else
      mode=light
      flavour=latte
      gtk_theme=catppuccin-latte-pink-standard
      icon_theme=Papirus-Light
      wallpaper=${wallpapers.catppuccin-latte.gnomeFilePath}
    fi

    caelestia scheme set -n catppuccin -f "$flavour" -m "$mode"
    caelestia wallpaper -N -f "$wallpaper"
    ${dconf} write /org/gnome/desktop/interface/color-scheme "'prefer-$mode'"
    ${dconf} write /org/gnome/desktop/interface/gtk-theme "'$gtk_theme'"
    ${dconf} write /org/gnome/desktop/interface/icon-theme "'$icon_theme'"
  '';

  # Restarts the shell without leaving the old instance behind. Each running
  # instance reserves its own frame, so a stale one shifts windows inward.
  restart-caelestia = pkgs.writeShellScriptBin "restart-caelestia" ''
    pattern='quickshell -p .*caelestia-shell'
    ${pkgs.procps}/bin/pkill -f "$pattern"
    for _ in $(seq 25); do
      ${pkgs.procps}/bin/pgrep -f "$pattern" >/dev/null || break
      sleep 0.2
    done
    ${pkgs.procps}/bin/pkill -KILL -f "$pattern" || true
    ${pkgs.util-linux}/bin/setsid caelestia-shell >/dev/null 2>&1 &
  '';
in
{
  home.packages = [
    toggle-mode
    restart-caelestia
  ];
  # shell.json is a real file, not a store symlink, so Caelestia's settings
  # page can save to it. Each activation merges the settings declared below
  # over what is there: keys set in this file win, everything else is kept.
  xdg.configFile."caelestia/shell.json".enable = false;
  home.activation.caelestiaShellConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    target="${config.xdg.configHome}/caelestia/shell.json"
    declared=${pkgs.writeText "caelestia-shell-settings.json" (builtins.toJSON config.programs.caelestia.settings)}
    run mkdir -p "$(dirname "$target")"
    if [ -L "$target" ]; then
      run rm "$target"
    fi
    if [ -f "$target" ] && ${pkgs.jq}/bin/jq -e . "$target" >/dev/null 2>&1; then
      merged="$(${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$target" "$declared")"
      run sh -c 'printf "%s\n" "$1" > "$2"' _ "$merged" "$target"
    else
      run install -m 644 "$declared" "$target"
    fi
  '';

  # Replace the gtk.css files caelestia generated before enableGtk was turned
  # off (Home Manager keeps the old ones as gtk.css.bak). Deliberately empty:
  # libadwaita apps then follow color-scheme live with their stock palette.
  xdg.configFile."gtk-3.0/gtk.css".text = "/* intentionally empty, see home/hyprland/caelestia.nix */\n";
  xdg.configFile."gtk-4.0/gtk.css".text = "/* intentionally empty, see home/hyprland/caelestia.nix */\n";

  programs.caelestia = {
    enable = true;
    # Red outline on the screen frame at or below 10%: pulsing on battery, dim while charging.
    package =
      inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.with-cli.overrideAttrs
        (old: {
          patches = (old.patches or [ ]) ++ [ ./caelestia-low-battery-border.patch ];
        });
    systemd = {
      enable = false; # start from Hyprland exec-once instead
    };
    settings = {
      general.apps = {
        terminal = [ "alacritty" ];
        audio = [ "pavucontrol" ];
        explorer = [ "yazi" ];
      };
      paths = {
        mediaGif = "~/Pictures/media.gif";
      };
    };
    cli = {
      enable = true;
      # toggle-mode owns the GTK side. Left on, caelestia forces the adw-gtk3
      # theme and writes colour overrides to ~/.config/gtk-{3,4}.0/gtk.css that
      # running apps never reload, so they stayed dark after switching to light.
      settings.theme.enableGtk = false;
    };
  };
}
