{ self, user, ... }: {
  flake.modules.homeManager.cocytus-user = {
    imports = with self.modules.homeManager; [
      desktop
      applications
      compositor
      gaming
      syncthing
      git
    ];

    home.stateVersion = "26.05";

    programs.home-manager.enable = true;
    home.shellAliases.penis = "z ~/local/nixos && pnix";

    nixpkgs.config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
  };

  flake.modules.nixos.home-preservation = {
    preservation.preserveAt."/persist".users.${user} = {
      commonMountOptions = [ "x-gvfs-trash" ];

      directories = [
        "Downloads"
        "Documents"
        "Pictures"
        "Videos"
        "local"
        ".ssh"
        ".cache/thumbnails"
      ];
    };
  };

  flake.modules.nixos.preservation.imports = [ self.modules.nixos.home-preservation ];
}
