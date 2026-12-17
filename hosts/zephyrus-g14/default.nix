{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/zephyrus-g14.nix
    ../../modules/hyprland.nix

    ../../modules/theme.nix
    ../../modules/fonts.nix
    ../../modules/music.nix
    # ../../modules/gaming.nix  # disabled: uninstalls Steam
    ../../modules/proton.nix
    ../../modules/docker.nix
    ../../modules/nix-gc.nix
    ../../modules/zram.nix
    ../../modules/ollama.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Default (LTS) kernel, deliberately NOT linuxPackages_latest: the NVIDIA 595
  # module fails to build against 7.x (os-interface.c relies on an implicit
  # <string.h>, now an error). No driver branch in 26.05 supports 7.x, and the
  # LTS branch gets security backports for far longer than a mainline release.
  boot.kernelPackages = pkgs.linuxPackages;

  networking.hostName = "zephyrus-g14";
  networking.networkmanager.enable = true;

  # Time zone
  time.timeZone = "Europe/Copenhagen";

  # Locale
  i18n.defaultLocale = "ca_ES.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ca_ES.UTF-8";
    LC_IDENTIFICATION = "ca_ES.UTF-8";
    LC_MEASUREMENT = "ca_ES.UTF-8";
    LC_MONETARY = "ca_ES.UTF-8";
    LC_NAME = "ca_ES.UTF-8";
    LC_NUMERIC = "ca_ES.UTF-8";
    LC_PAPER = "ca_ES.UTF-8";
    LC_TELEPHONE = "ca_ES.UTF-8";
    LC_TIME = "ca_ES.UTF-8";
  };

  # GNOME as fallback desktop
  services.xserver.enable = true;
  services.desktopManager.gnome.enable = true;

  # SDDM display manager
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = with pkgs; [
      qt6.qt5compat
      qt6.qtmultimedia
      qt6.qtsvg
    ];
  };

  environment.systemPackages = [
    (pkgs.sddm-astronaut.override {
      embeddedTheme = "pixel_sakura";
    })
  ];
  services.displayManager.defaultSession = "hyprland";

  # Keyboard layout
  services.xserver.xkb = {
    layout = "es";
    variant = "cat";
  };
  console.keyMap = "es";

  # Printing
  services.printing.enable = true;

  # Firmware updates (LVFS). Does not update anything automatically —
  # query with `fwupdmgr get-devices` / `fwupdmgr get-updates`.
  services.fwupd.enable = true;

  # Sound (pipewire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth.enable = true;

  # User
  users.users.alex = {
    isNormalUser = true;
    description = "Alex";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Firefox
  programs.firefox.enable = true;

  # nix-ld for dynamically linked binaries (uv, etc.)
  programs.nix-ld.enable = true;

  # Unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.variables.EDITOR = "nvim";

  system.stateVersion = "25.11";
}
