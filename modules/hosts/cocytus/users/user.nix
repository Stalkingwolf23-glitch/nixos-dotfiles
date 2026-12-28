{ user, self, ... }:
let
  inherit (builtins) attrValues;
in {
  modules.home.hosts.cocytus = {
    imports =
      attrValues self.modules.home.style
      ++ attrValues self.modules.home.applications
      ++ attrValues self.modules.home.music
      ++ attrValues self.modules.home.compositor
      ++ attrValues self.modules.home.gaming
      ++ attrValues self.modules.home.desktop
      ++ attrValues self.modules.home.cocytus;

    home.stateVersion = "25.05";

    programs.home-manager.enable = true;
    home.shellAliases.penis = "z ~/local/nixos && pnix";

    nixpkgs.config = {
      allowUnfree = true;
      allowUnfreePredicate = _: true;
    };
  };

  modules.nixos.preservation.home = {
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
        ".config/dconf"
      ];

      files = [ ".windows-serial" ];
    };
  };
}
