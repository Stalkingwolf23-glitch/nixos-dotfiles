{
  modules.home.cocytus.audio = {
    imports = [
      ./_deepfilter-mono.nix
      ./_headset-eq.nix
    ];

    services.pipewire = {
      enable = true;
      configs = {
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
