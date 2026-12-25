{ inputs, ... }: {
  pins.millennium-nix = {
    url = "https://github.com/LucasOe/millennium-nix";
    follows.nixpkgs = "nixpkgs";
  };

  modules.home.gaming.millennium = { pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      millenniumPkgs = inputs.millennium-nix.legacyPackages.${system};
    in {
      imports = [ inputs.millennium-nix.homeManagerModules.default ];

      programs.millennium = {
        enable = true;

        themes = with millenniumPkgs.millenniumThemes; [ graphite-steam ];
        plugins = with millenniumPkgs.millenniumPlugins; [
          extendium
          protondb
          protondb-library-badges
          size-on-disk
          steam-librarian
          steam-easygrid
        ];

        extensions = [
          "kdbmhfkmnlmbkgbabkdealhhbfhlmmon"
          "dnhpnfgdlenaccegplpojghhmaamnnfp"
        ];

        config = {
          plugins.enabledPlugins = [
            "extendium"
            "protondb"
            "protondb-library-badges"
            "size-on-disk"
            "steam-librarian"
            "steam-easygrid"
          ];
          themes = {
            activeTheme = "graphite-steam";

            conditions.graphite-steam = {
              Font = "Steam";
              "Hide Add shelf" = "yes";
              "Hide URL bar" = "no";
              "Open at launch" = "Home";
              "Start page" = "Library";
            };

            themeColors.graphite-steam = {
              "--gr-accent" = "#89b4fa";
              "--gr-bg" = "#1e1e2e";
              "--gr-border" = "#45475a";
              "--gr-play" = "#89b4fa";
              "--gr-play-text" = "#11111b";
              "--gr-surface" = "#181825";
              "--gr-surface-2" = "#313244";
              "--gr-surface-3" = "#45475a";
              "--gr-text" = "#cdd6f4";
              "--gr-text-2" = "#bac2de";
              "--gr-text-3" = "#a6adc8";
            };
          };
        };
      };
    };
}
