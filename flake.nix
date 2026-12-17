{
  description = "NixOS configuration";

  inputs = {
    # Pinned to a release channel on purpose. There is no "latest stable" alias —
    # bump this by hand (~every 6 months) when the current release goes EOL.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Used for packages broken on, or lagging badly behind, the stable channel
    # (vscode: 26.05's builder hardcodes a ripgrep path that moved in VS Code
    # 1.122.0; claude-code: stable is many releases behind; hyprland: stable is
    # frozen on 0.55.x — see modules/hyprland.nix).
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The desktop character (home/programs/zephy.nix). It has no remote yet, so
    # it is taken from its local checkout: the lock file pins a commit, and
    # `nix flake update zephy` picks up newer ones.
    zephy = {
      url = "git+file:///home/alex/Projectes/zephy";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, nixpkgs-unstable, home-manager, ... }:
    let
      system = "x86_64-linux";

      # Imported once and handed to every module as `pkgs-unstable`, so modules
      # don't each evaluate their own copy of nixpkgs.
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      # `nix fmt` formats the tree with nixfmt.
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt-tree;

      nixosConfigurations = {
        zephyrus-g14 = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs pkgs-unstable; };
          modules = [
            ./hosts/zephyrus-g14
            home-manager.nixosModules.home-manager
            {
              home-manager.backupFileExtension = "bak";
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs pkgs-unstable; };
              home-manager.sharedModules = [
                inputs.caelestia-shell.homeManagerModules.default
              ];
              home-manager.users.alex = ./home;
            }
          ];
        };
      };
    };
}
