{ inputs, ... }: {
  pins.umbriel = {
    url = "https://github.com/noctalia-dev/umbriel";
    release = "*";
  };

  modules.nixos.compositor.umbriel = {
    lib,
    config,
    pkgs,
    ...
  }: {
    imports = [ inputs.umbriel.nixosModules.default ];

    config = lib.mkIf (config.compositor == "umbriel") {
    nix.settings = {
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };

      programs.umbriel = {
        enable = true;
        portalPackage = pkgs.xdg-desktop-portal-umbriel;
      };

      xdg.portal = {
        config.umbriel = {
          default = [ "umbriel" "gtk" ];
          "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
        };
      };
    };
  };

  modules.home.compositor.umbriel = {
    lib,
    config,
    ...
  }: {
    imports = [
      inputs.umbriel.homeModules.default
      ./_input.nix
      ./_animations.nix
      ./_autostart.nix
      ./_layout.nix
      ./_output.nix
      ./_rules.nix
      ./_overview.nix
    ];

    config = lib.mkIf (config.compositor == "umbriel") {
      programs.umbriel = {
        enable = true;
        settings.general = {
          xwayland = true;
          show_cheatsheet = false;
          focus_on_activate = false;
          honor_restored_maximize = true;
        };
      };
    };
  };
}
