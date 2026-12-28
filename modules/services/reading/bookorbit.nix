{
  pins.bookorbit = {
    url = "https://github.com/bookorbit/bookorbit";
    flake = false;
    release = "*";
  };

  modules.nixos.services.bookorbit = { config, pkgs, inputs, ... }: {
    services.bookorbit = {
      enable = true;
      package =
        pkgs.bookorbit.overrideAttrs (old: {
          preBuild = (old.preBuild or "") + ''
            pnpm --filter @bookorbit/types build
          '';
          src = inputs.bookorbit;
          version = "3.14.0";

          pnpmDeps = old.pnpmDeps.overrideAttrs (_: {
            outputHash = "sha256-5J3axHZsGDFgnaJ31Nw50bW/byM92DkUZOGdkd6nAIM=";
          });
        });
      environment = {
        HOST = "127.0.0.1";
        PORT = 3001;
      };
      environmentFile = config.security.nix-secrets.secrets.bookorbit-env.path;
    };

    systemd.services.bookorbit.serviceConfig = {
      Restart = "on-failure";
      RestartSec = "5s";
    };
    services.tailscale.localServe.bookorbit = 3001;
  };

  modules.nixos.naraka-secrets.bookorbit-secrets = {
    security.nix-secrets.secrets = {
      bookorbit-env = { };
    };
  };
}
