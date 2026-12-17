{ pkgs, inputs, ... }:

{
  # Zephy: a desktop character that walks along the bottom of the screen and
  # can be talked to. Started with the session and bound to keys in
  # home/hyprland/hyprland.lua. It talks through the `claude` CLI (ai.nix).
  home.packages = [ inputs.zephy.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
