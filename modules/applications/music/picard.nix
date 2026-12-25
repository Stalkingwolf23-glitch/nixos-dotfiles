{
  modules.home.music.scrobbler = { pkgs, inputs, ... }: {
    home.packages = [ inputs.nix-assets.packages.${pkgs.stdenv.hostPlatform.system}.picard ];
  };

  modules.nixos.preservation.picard = {user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/MusicBrainz"
        ".local/share/MusicBrainz/Picard/plugins3"
      ];
    };
  };
}
