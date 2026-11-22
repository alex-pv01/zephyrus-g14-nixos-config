{ config, pkgs, pkgs-unstable, ... }:

{
  imports = [
    ./caelestia.nix
  ];
  wayland.windowManager.hyprland = {
    enable = true;
    # Must stay the same package as programs.hyprland in modules/hyprland.nix —
    # see that file for why it comes from nixpkgs-unstable.
    package = pkgs-unstable.hyprland;

    # Portals are owned by the NixOS module alone. With a portal set here, Home
    # Manager points NIX_XDG_DESKTOP_PORTAL_DIR at the user profile, which holds
    # only hyprland.portal — hiding the system's gtk portal, so the Settings
    # (dark/light) and FileChooser interfaces silently never came up.
    portalPackage = null;

    # Hyprland >= 0.57 reads only hyprland.lua. The config is a plain Lua file
    # rather than Nix `settings`, so it can be checked on its own
    # (`Hyprland --verify-config -c home/hyprland/hyprland.lua`) and reads like
    # the upstream docs. Home Manager prepends the systemd session hook.
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
