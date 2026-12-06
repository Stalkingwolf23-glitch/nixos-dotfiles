{ self, ... }: {
  modules.nixos.cocytus.disko = {
    imports = [
      self.modules.nixos.storage.disko-base
      (import ../../../system/disko/_zfs.nix { persistence = true; })
    ];
    networking.hostId = "8425e349";
  };
}
