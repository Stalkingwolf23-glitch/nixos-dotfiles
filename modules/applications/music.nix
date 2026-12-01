{
  self,
  user,
  ...
}: {
  pins.sonora.url = "https://github.com/sonorahq/sonora";

  flake.modules.homeManager.scrobbler = {
    pkgs,
    inputs,
    ...
  }: {
    imports = [inputs.sonora.homeManagerModules.default];
    home.packages = with pkgs; [nicotine-plus] ++ [inputs.nix-assets.packages.${pkgs.system}.picard];

    services.rescrobbled = {
      enable = true;
      settings = {
        "lastfm-key-file" = "/run/nix-secrets/secrets/lastfm_key";
        "lastfm-secret-file" = "/run/nix-secrets/secrets/lastfm_secret";
        "listenbrainz-token-file" = "/run/nix-secrets/secrets/listenbrainz";

        "use-track-start-timestamp" = true;
        "player-ignorelist" = ["zen.*"];
      };
    };

    programs.sonora = {
      enable = true;
      settings = {
        gapless = true;
        normalisation = false;
        stream_quality = "hi-res";
        keep_tracks = true;
        cache_gb = 2;
        check_updates = false;
        auto_update = false;
        close_to_tray = true;
        tray_icon = true;
        discord_presence = true;
        discord_name = "title";
        discord_show_paused = false;
        discord_badge = false;
        discord_without_details = false;
        discord_hide_on_connect = false;
        discord_sonora_button = false;
        discord_provider_button = true;
        artwork_for_local_files = true;
        discord_upload_covers = true;

        appearance = {
          theme = "noctalia";
          adaptive_theme = false;
          transparent = true;
          transparency = 0.1;
          server_side_decorations = true;
          window_rounding = "square";
          player_bar_layout = "classic";
          player_bar_island_page = true;
          player_bar_transparent = true;
          player_bar_time_left = false;
        };
        gapless = true;
        local_folders = ["/home/${user}/Music"];
      };
    };
  };

  flake.modules.homeManager.applications.imports = [self.modules.homeManager.scrobbler];

  flake.modules.nixos.music-preservation = {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/MusicBrainz"
        ".config/rescrobbled"
        ".config/nicotine"
        ".local/share/nicotine/incomplete"
        ".config/sonora"
        ".local/share/sonora"
        ".cache/sonora/youtube"
        ".cache/sonora/subsonic"
      ];
      files = [
        ".local/share/nicotine/downloads.json"
        ".local/share/nicotine/uploads.json"
        ".local/share/nicotine/wishlist.json"
      ];
    };
  };

  flake.modules.nixos.preservation.imports = [self.modules.nixos.music-preservation];

  flake.modules.nixos.music-secrets = {
    security.nix-secrets.secrets = {
      lastfm_key = {
        recipients = ["cocytus"];
        owner = "${user}";
      };
      lastfm_secret = {
        recipients = ["cocytus"];
        owner = "${user}";
      };
      listenbrainz = {
        recipients = ["cocytus"];
        owner = "${user}";
      };
    };
  };

  flake.modules.nixos.cocytus-secrets.imports = [self.modules.nixos.music-secrets];
}
