{ config, pkgs, ... }:

{
  # Hyprland comes from nixpkgs (0.55.4), NOT the hyprwm flake input.
  # Two upstream problems forced this:
  #   - v0.57.0 removed hyprlang config support; it reads only hyprland.lua, so it
  #     ignores this host's hyprland.conf and comes up with no keybinds and no shell.
  #   - v0.56.2, the last hyprlang-capable release, cannot be built: its CMake wants
  #     `glaze 7...<8` but the nixpkgs it pins carries glaze 8.0.0, so the configure
  #     step falls back to FetchContent and dies in the sandbox with no network.
  # nixpkgs 0.55.4 still reads hyprland.conf and is cached, so no local compile.
  # Revisit only together with a configType = "lua" migration of home/hyprland.
  programs.hyprland = {
    enable = true;
    package = pkgs.hyprland;
    portalPackage = pkgs.xdg-desktop-portal-hyprland;
  };

  # GTK portal for libadwaita settings (dark/light mode in Nautilus, etc.)
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
}
