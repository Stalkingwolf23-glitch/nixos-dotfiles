{
  modules.nixos.common.defaults = { pkgs, inputs, ... }: {
    environment.systemPackages = with pkgs; [
      cachix
      wget
      zsh
      git
      dix
      (pkgs.callPackage "${inputs.pnix}/package.nix" {})
    ];
    nixpkgs.config.allowUnfree = true;

    environment.localBinInPath = true;

    documentation = {
      enable = false;
      dev.enable = false;
      doc.enable = false;
      info.enable = false;
      man.enable = false;
      nixos.enable = false;
    };
  };
}
