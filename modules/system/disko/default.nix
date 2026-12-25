{
  pins.disko = {
    url = "https://github.com/nix-community/disko";
    follows.nixpkgs = "nixpkgs";
  };

  modules.nixos.storage.disko-base = { inputs, ... }: {
    imports = [
      inputs.disko.nixosModules.disko
    ];
    boot.zfs.forceImportRoot = false;
  };
}
