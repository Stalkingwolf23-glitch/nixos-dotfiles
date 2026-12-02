{ self, ... }: {
  flake.modules.homeManager.updater = { pkgs, user, ... }: {
    home.packages = [
      (pkgs.writeShellApplication {
        name = "update";
        text = ''
          builder="naraka" user="${user}"
          mode="switch"
          host="cocytus"

          for arg in "$@"; do
            case "$arg" in
              switch|boot|test|build) mode="$arg" ;;
              cocytus|naraka) host="$arg" ;;
              *) printf 'Unknown mode or host: %s\n' "$arg" >&2; exit 1 ;;
            esac
          done

          target_args=()
          if [[ "$host" != "cocytus" ]]; then
            target_args=(--target-host="$user@$host")
          fi

          git -C "/home/${user}/local/nixos" add --intent-to-add -- .
          nh os "$mode" --build-host="$user@$builder" --hostname="$host" "''${target_args[@]}"
        '';
      })
    ];
  };

  flake.modules.homeManager.terminal.imports = [ self.modules.homeManager.updater ];
}
