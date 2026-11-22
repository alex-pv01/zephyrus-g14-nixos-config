{ config, pkgs, pkgs-unstable, ... }:

{
  # Hyprland comes from nixpkgs-unstable, NOT the stable channel and NOT the
  # hyprwm flake:
  #   - stable 26.05 is frozen on 0.55.x, the last line that reads hyprland.conf;
  #   - 0.57 dropped hyprlang entirely and reads only hyprland.lua, which is what
  #     home/hyprland now provides;
  #   - unstable's build is on cache.nixos.org, so there is no local C++ compile
  #     (the hyprwm flake has no binary cache configured here: ~50 derivations).
  # Once the stable channel carries >= 0.57 (NixOS 26.11), switch this and
  # home/hyprland/default.nix back to plain `pkgs` — the two must always match.
  programs.hyprland = {
    enable = true;
    package = pkgs-unstable.hyprland;
    portalPackage = pkgs-unstable.xdg-desktop-portal-hyprland;
  };

  # GTK portal for libadwaita settings (dark/light mode in Nautilus, etc.)
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
}
