{ config, pkgs, pkgs-unstable, ... }:

{
  home.packages = [
    # From unstable: claude-code moves fast and 26.05 lags well behind
    # (2.1.223 on stable vs 2.1.318 on unstable).
    pkgs-unstable.claude-code
  ];
}
