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
        (pkgs.bookorbit.override {
          pnpm_11 = pkgs.pnpm_12;
        }).overrideAttrs (old: {
          preBuild = (old.preBuild or "") + ''
            pnpm --filter @bookorbit/types build
          '';
          src = inputs.bookorbit;
          version = "3.13.0";

          pnpmDeps = old.pnpmDeps.overrideAttrs (_: {
            outputHash = "sha256-QknCC+/L0QI6gOABoKkNy8ToVX/ZHKGd7EocvDU0WBo=";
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
      bookorbit-env.recipients = [ "naraka" ];
    };
  };
}
