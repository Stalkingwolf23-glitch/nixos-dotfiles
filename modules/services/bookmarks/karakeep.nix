{
  modules.nixos.services.karakeep = {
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
}
