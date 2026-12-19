{user, ...}: {
  pins = {
    openclaw = {
      url = "https://github.com/openclaw/nix-openclaw";
      ref = "v2026.12.8";
      follows = {
        nixpkgs = "nixpkgs";
        home-manager = "home-manager";
      };
    };
    ponytail = {
      url = "https://github.com/DietrichGebert/ponytail";
      flake = false;
    };
  };

  modules.nixos.services.openclaw = {
    services.tailscale.localServe.openclaw = 18789;
  };

  modules.home.openclaw = { osConfig, inputs, pkgs,  ... }: {
    imports = [ inputs.openclaw.homeManagerModules.openclaw ];
    nixpkgs.overlays = [ inputs.openclaw.overlays.default ];

    programs.openclaw = {
      enable = true;
      bundledPlugins.goplaces.enable = false;
      instances.default = {
        package = inputs.openclaw.packages.${pkgs.stdenv.hostPlatform.system}.openclaw-gateway;
        logPath = "/home/${user}/.openclaw/gateway.log";
        environment.OPENCLAW_GATEWAY_TOKEN = osConfig.security.nix-secrets.secrets.openclaw-token.path;

        config = {
          plugins = {
            load.paths = [ "${inputs.openclaw.packages.${pkgs.stdenv.hostPlatform.system}.openclaw-runtime-plugin-parallel}" ];
            entries = {
              parallel.enabled = true;
              device-pair.config.publicUrl = "wss://openclaw.tail090b60.ts.net";
            };
          };
          agents = {
            defaults = {
              model = {
                primary = "openai/gpt-6.2-sol";
                "openai/gpt-6.2-sol".agentRuntime.id = "openclaw";
              };
              userTimezone = "Asia/Singapore";
            };
            entries.main.newSessionPermissionMode = "guarded";
          };
          mcp.servers.nixos = {
            command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
            supportsParallelToolCalls = true;
          };
          skills.load.extraDirs = [ "${inputs.ponytail}/skills" ];


          gateway = {
            mode = "local";
            bind = "loopback";
            tailscale.mode = "off";
            controlUi.allowedOrigins = [ "https://openclaw.tail090b60.ts.net" ];
            trustedProxies = [ "127.0.0.1" "::1" ];
            auth = {
              mode = "token";
              allowTailscale = false;
              token = { source = "env"; provider = "default"; id = "OPENCLAW_GATEWAY_TOKEN"; };
            };
          };
          secrets.providers.gateway = {
            source = "file";
            mode = "singleValue";
            path = osConfig.security.nix-secrets.secrets.openclaw-token.path;
          };
          tools = {
            profile = "full";
            web.search.provider = "parallel-free";
            deny = [ "group:nodes" ];
            fs.workspaceOnly = true;
            elevated.enabled = false;
            exec = {
              host = "gateway";
              security = "full";
              ask = "always";
              applyPatch.workspaceOnly = true;
            };
          };
        };
      };
    };

    systemd.user.services.openclaw-gateway = {
      Install.WantedBy = ["default.target"];
      Service = {
        UMask = "0077";
        Environment = [ "OPENCLAW_DISABLE_CRON_HOST_EXECUTION=1" ];
      };
    };
  };

  modules.nixos.naraka-secrets.openclaw = {
    security.nix-secrets.secrets = {
      openclaw-token = {
        recipients = [ "naraka" ];
        owner = "${user}";
        mode = "0400";
      };
    };
  };
}
