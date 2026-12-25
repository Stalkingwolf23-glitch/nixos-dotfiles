{
  pins.sonora = {
    url = "https://github.com/sonorahq/sonora";
    release = "*";
  };

  modules.home.music.sonora = { inputs, ... }: {
    imports = [ inputs.sonora.homeManagerModules.default ];

    nix.settings = {
      extra-substituters = [ "https://sonora.cachix.org" ];
      extra-trusted-public-keys = [ "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q=" ];
    };

    programs.sonora = {
      enable = true;
      settings = {
        playback = {
          gapless = true;
          normalisation = false;
          stream_quality = "hi-res";
        };

        library = {
          keep_tracks = true;
          cache_gb = 2;
        };

        updates = {
          check = false;
          install = false;
        };

        general = {
          close_to_tray = true;
          tray_icon = true;
        };

        discord = {
          presence = true;
          name = "title";
          show_paused = false;
          badge = false;
          without_details = false;
          hide_on_connect = false;
          sonora_button = false;
          provider_button = true;
          local_artwork = true;
          upload_covers = true;
        };

        appearance = {
          theme = "noctalia";
          adaptive_theme = false;
        };

        window = {
          transparent = true;
          transparency = 0.1;
          server_side_decorations = true;
          rounding = "square";
        };

        player_bar = {
          layout = "classic";
          island_page = true;
          transparent = true;
          time_left = false;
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
