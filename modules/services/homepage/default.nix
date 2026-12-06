{
  modules.nixos.services.homepage = {config, ...}: {
    imports = [
      ./_services.nix
      ./_glances.nix
      ./_settings.nix
      ./_widget.nix
    ];

    services.homepage-dashboard = {
      enable = true;
      environmentFiles = [ config.security.nix-secrets.secrets.homepage-env.path ];
      allowedHosts = "naraka.tail090b60.ts.net";
      listenPort = 8082;
    };
  };

  modules.nixos.naraka-secrets.homepage-secrets = {
    security.nix-secrets.secrets = {
      homepage-env.recipients = [ "naraka" ];
    };
  };
}
