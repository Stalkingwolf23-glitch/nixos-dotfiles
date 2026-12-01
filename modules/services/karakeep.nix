{ self, ... }: {
  flake.modules.nixos.karakeep = {
    services.karakeep = {
      enable = true;
      extraEnvironment = {
        PORT = "3002";
        DISABLE_SIGNUPS = "true";
        DISABLE_NEW_RELEASE_CHECK = "true";
      };
    };
    services.tailscale.localServe.karakeep = 3002;
  };

  flake.modules.nixos.services.imports = [ self.modules.nixos.karakeep ];
}
