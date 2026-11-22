{ config, pkgs, ... }:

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
in
{
  home.packages = [ toggle-mode ];
  xdg.configFile."caelestia/shell.json".force = true;

  # Replace the gtk.css files caelestia generated before enableGtk was turned
  # off (Home Manager keeps the old ones as gtk.css.bak). Deliberately empty:
  # libadwaita apps then follow color-scheme live with their stock palette.
  xdg.configFile."gtk-3.0/gtk.css".text = "/* intentionally empty, see home/hyprland/caelestia.nix */\n";
  xdg.configFile."gtk-4.0/gtk.css".text = "/* intentionally empty, see home/hyprland/caelestia.nix */\n";

  programs.caelestia = {
    enable = true;
    systemd = {
      enable = false; # start from Hyprland exec-once instead
    };
    settings = {
      general.apps = {
        terminal = [ "alacritty" ];
        audio = [ "pavucontrol" ];
        explorer = [ "yazi" ];
      };
      bar.status = {
        showBattery = true;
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
