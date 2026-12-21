{
  modules.home.music.tidal-dl = { pkgs, inputs, ... }: {
    home.packages = [ inputs.nix-assets.packages.${pkgs.stdenv.hostPlatform.system}.tidal-dl-ng ];
  };

  modules.nixos.preservation.tidal-dl = { user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/tidal_dl_ng-dev"
      ];
    };
  };
}
