{
  modules.home.cocytus.audio = { pkgs, ... }: {
    services.pipewire = {
      enable = true;
      extraLadspaPackages = [ pkgs.deepfilternet ];
      configs = {
        "99-deepfilternet" = {
          "context.properties" = {
            "link.max-buffers" = 16;
            "core.daemon" = true;
            "core.name" = "pipewire-0";
            "module.x11.bell" = false;
            "module.access" = true;
            "module.jackdbus-detect" = false;
          };

          "context.modules" = [
            {
              name = "libpipewire-module-filter-chain";
              args = {
                "node.description" = "DeepFilter Noise Canceling source";
                "media.name" = "DeepFilter Noise Canceling source";
                "filter.graph".nodes = [
                  {
                    type = "ladspa";
                    name = "DeepFilter Mono";
                    plugin = "${pkgs.deepfilternet}/lib/ladspa/libdeep_filter_ladspa.so";
                    label = "deep_filter_mono";
                    control = {
                      "Attenuation Limit (dB)" = 100;
                    };
                  }
                ];
                "audio.rate" = 48000;
                "audio.position" = "[MONO]";
                "capture.props.target.object" = "alsa_input.usb-Solid_State_System_Co._Ltd._MMX_150-00.mono-fallback";
                "playback.props.media.class" = "Audio/Source";
              };
            }
          ];
        };

        "10-rates" = {
          "context.properties" = {
            "default.clock.rate" = 48000;
            "default.clock.allowed-rates" = [
              44100
              48000
            ];
            "default.clock.quantum" = 2048;
            "default.clock.min-quantum" = 1024;
          };
        };
      };
    };
  };

  modules.nixos.preservation.pipewire = {user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".local/state/wireplumber"
      ];
    };
  };
}
