{
  inputs,
  ...
}: {
  pins.rgd = {
    url = "https://github.com/Rolv-Apneseth/rgd";
    flake = false;
  };

  modules.home.gaming.gameLauncher = { pkgs, ... }: {
    imports = [
      ./_script.nix
      ./_theme.nix
    ];

    nixpkgs.overlays = [
      (import ./_overlay.nix inputs)
    ];

    programs.rofi = {
      enable = true;
      plugins = with pkgs; [
        rofi-games
      ];
    };
    home.packages = with pkgs; [
      rgd
    ];
  };
}
