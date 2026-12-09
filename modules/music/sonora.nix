{
  pins.sonora = {
    url = "https://github.com/sonorahq/sonora";
    follows.nixpkgs = "nixpkgs";
  };

  modules.home.music.sonora = { inputs, ... }: {
    imports = [ inputs.sonora.homeManagerModules.default ];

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
      };
    };
  };

  modules.nixos.preservation.sonora = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/sonora"
        ".local/share/sonora"
        ".cache/sonora/youtube"
        ".cache/sonora/subsonic"
      ];
    };
  };
}
