{ inputs, ... }: {
  pins.aagl.url = "https://github.com/ezKEa/aagl-gtk-on-nix";

  modules.nixos.gaming.aagl = { lib, ... }: {
    imports = [ inputs.aagl.nixosModules.default ];
    nix.settings = lib.mkMerge [
      inputs.aagl.nixConfig
      {
        extra-substituters = [ "https://ezkea.cachix.org" ];
        extra-trusted-public-keys = [
          "ezkea.cachix.org-1:ioBmUbJTZIKsHmWWXPe1FSFbeVe+afhfgqgTSNd34eI="
        ];
      }
    ];
    programs.honkers-railway-launcher.enable = true;
  };

  modules.nixos.preservation.aagl-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/share/honkers-railway-launcher" ];
    };
  };
}
