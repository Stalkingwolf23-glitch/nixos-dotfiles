{ pkgs, ... }:
let
  headsetPreset = pkgs.writeText "hifiman-XS.txt" ''
    Preamp: -5.4 dB
    Filter 1: ON PK Fc 70 Hz Gain -2.5 dB Q 0.50
    Filter 2: ON LSC Fc 105 Hz Gain 5.5 dB Q 0.71
    Filter 3: ON PK Fc 300 Hz Gain -1.0 dB Q 1.40
    Filter 4: ON PK Fc 950 Hz Gain -2.3 dB Q 1.80
    Filter 5: ON PK Fc 1900 Hz Gain 5.3 dB Q 0.80
    Filter 6: ON PK Fc 2960 Hz Gain -5.4 dB Q 2.10
    Filter 7: ON PK Fc 6500 Hz Gain -1.8 dB Q 6.00
    Filter 8: ON PK Fc 7900 Hz Gain -2.0 dB Q 6.00
    Filter 9: ON HSC Fc 8000 Hz Gain 1.5 dB Q 0.71
    Filter 10: ON PK Fc 12000 Hz Gain -3.0 dB Q 2.00
  '';
in {
  services.pipewire.configs."91-headset-parametric-eq"."context.modules" = [
    {
      name = "libpipewire-module-filter-chain";
      args = {
        "node.description" = "HIFIMAN XS EQ";
        "audio.position" = [ "FL" "FR" ];

        "filter.graph" = {
          nodes = [
            {
              type = "builtin";
              name = "eq";
              label = "param_eq";
              config.filename = "${headsetPreset}";
            }
          ];
          inputs = [ "eq:In 1" "eq:In 2" ];
          outputs = [ "eq:Out 1" "eq:Out 2" ];
        };

        "capture.props" = {
          "node.name" = "headset_eq";
          "media.class" = "Audio/Sink";
        };
        "playback.props" = {
          "node.passive" = true;
          "node.dont-fallback" = true;
          "node.linger" = true;
          "target.object" = "alsa_output.usb-FIIO_FiiO_K11-01.analog-stereo";
        };
      };
    }
  ];
}
