{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Catppuccin GTK themes, selected by toggle-mode (home/hyprland/caelestia.nix):
    # catppuccin-mocha-pink-standard (dark) / catppuccin-latte-pink-standard (light)
    (catppuccin-gtk.override {
      accents = [ "pink" ];
      variant = "mocha";
    })
    (catppuccin-gtk.override {
      accents = [ "pink" ];
      variant = "latte";
    })

    # Catppuccin cursors
    catppuccin-cursors.mochaPink

    # Papirus icons with Rose Pine-matching folders (both dark/light)
    (catppuccin-papirus-folders.override {
      flavor = "mocha";
      accent = "mauve";
    })
    (catppuccin-papirus-folders.override {
      flavor = "latte";
      accent = "rosewater";
    })

    # Bibata cursor (alternative)
    bibata-cursors
  ];

  # Set GTK theme system-wide via dconf
  programs.dconf.enable = true;

  # Qt theming to match GTK
  qt = {
    enable = true;
    platformTheme = "gtk2";
    style = "gtk2";
  };
}
