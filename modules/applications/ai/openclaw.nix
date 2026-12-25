{
  modules.home.applications.openclaw = {inputs, pkgs, ...}: {
    home.packages = [ inputs.nix-assets.packages.${pkgs.stdenv.hostPlatform.system}.openclaw-desktop ];
  };

  modules.nixos.preservation.openclaw = {user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/ai.openclaw.linux"
        ".local/share/ai.openclaw.linux"
        ".openclaw"
      ];
    };
  };
}
