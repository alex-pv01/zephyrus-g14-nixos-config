{ pkgs, inputs, ... }:

{
  home.packages = [
    inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps
    inputs.winapps.packages.${pkgs.stdenv.hostPlatform.system}.winapps-launcher
    # FreeRDP 3 is what winapps shells out to for the seamless windows
    pkgs.freerdp
  ];
}
