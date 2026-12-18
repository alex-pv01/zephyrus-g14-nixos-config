{ pkgs, ... }:

let
  # Updates the lock file and builds the result, but never activates it:
  # switching stays a manual step. A failed build puts the old lock file back,
  # so the repo always describes a system that builds.
  # Usage: update-system [input ...]   (default: the inputs listed below)
  update-system = pkgs.writeShellApplication {
    name = "update-system";
    runtimeInputs = with pkgs; [
      nix
      git
      libnotify
      coreutils
    ];
    text = ''
      repo="$HOME/nixos-config"
      log="''${XDG_CACHE_HOME:-$HOME/.cache}/update-system.log"
      target=".#nixosConfigurations.zephyrus-g14.config.system.build.toplevel"

      # Only inputs that are reasonably safe to move without reading release
      # notes. nixpkgs-unstable (Hyprland, VS Code) is left to manual updates.
      if [ "$#" -gt 0 ]; then
        inputs=("$@")
      else
        inputs=(nixpkgs home-manager caelestia-shell)
      fi

      cd "$repo"
      backup="$(mktemp)"
      cp flake.lock "$backup"

      {
        echo "== $(date -Is) updating: ''${inputs[*]}"
        nix flake update "''${inputs[@]}"
      } >"$log" 2>&1 || {
        cp "$backup" flake.lock
        rm -f "$backup"
        notify-send -u critical "System update failed" "Could not update the lock file. Log: $log"
        exit 1
      }

      if cmp -s "$backup" flake.lock; then
        rm -f "$backup"
        echo "Already up to date."
        exit 0
      fi

      if nix build --no-link "$target" >>"$log" 2>&1; then
        rm -f "$backup"
        notify-send "System update ready" "Built successfully. Apply with: sudo nixos-rebuild switch --flake ~/nixos-config"
        echo "Update built. Apply with: sudo nixos-rebuild switch --flake ~/nixos-config"
      else
        cp "$backup" flake.lock
        rm -f "$backup"
        notify-send -u critical "System update failed" "The new versions do not build; lock file restored. Log: $log"
        echo "Build failed; flake.lock restored. See $log" >&2
        exit 1
      fi
    '';
  };
in
{
  home.packages = [ update-system ];

  # Weekly, and only on mains power: an update can mean a long local build.
  systemd.user.services.update-system = {
    Unit = {
      Description = "Update flake inputs and build (without activating)";
      ConditionACPower = true;
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${update-system}/bin/update-system";
    };
  };
  systemd.user.timers.update-system = {
    Unit.Description = "Weekly system update build";
    Timer = {
      OnCalendar = "weekly";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
