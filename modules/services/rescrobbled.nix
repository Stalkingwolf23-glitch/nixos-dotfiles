{ user, ... }: {
  modules.home.music.rescrobbled = {
    services.rescrobbled = {
      enable = true;
      settings = {
        "lastfm-key-file" = "/run/nix-secrets/secrets/lastfm_key";
        "lastfm-secret-file" = "/run/nix-secrets/secrets/lastfm_secret";
        "listenbrainz-token-file" = "/run/nix-secrets/secrets/listenbrainz";

        "use-track-start-timestamp" = true;
        "player-ignorelist" = [ "zen.*" ];
      };
    };
  };

  modules.nixos.secrets.rescrobbled = {
    security.nix-secrets.secrets = {
      lastfm_key = {
        recipients = [ "cocytus" ];
        owner = "${user}";
      };
      lastfm_secret = {
        recipients = [ "cocytus" ];
        owner = "${user}";
      };
      listenbrainz = {
        recipients = [ "cocytus" ];
        owner = "${user}";
      };
    };
  };

  modules.nixos.preservation.rescrobbled = {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".config/rescrobbled" ];
    };
  };
}
