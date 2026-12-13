{
  modules.home.applications.openclaw = {inputs, pkgs, ...}: {
    home.packages = [ inputs.nix-assets.packages.${pkgs.stdenv.hostPlatform.system}.openclaw-desktop ];
  };
}
