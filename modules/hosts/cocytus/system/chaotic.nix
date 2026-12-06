{ inputs, ... }: {
  pins.chaotic = {
    url = "https://github.com/chaotic-cx/nyx";
    ref = "nyxpkgs-unstable";
  };

  modules.nixos.cocytus-system.chaotic = {
    nixpkgs.overlays = [
      inputs.chaotic.overlays.default
    ];

    imports = with inputs.chaotic.nixosModules; [
      nyx-cache
      nyx-overlay
      nyx-registry
    ];

    nixpkgs.config.allowUnfree = true;
  };
}
