{ self, ... }: {
  flake.modules.nixos.homepage = {config, lib, ...}: {
    services.homepage-dashboard = {
      enable = true;
      environmentFile = config.security.nix-secrets.secrets.homepage-env.path;
      allowedHosts = "naraka.tail090b60.ts.net";
      listenPort = 8082;

      widgets = [
        {
          resources = {
            label = "Naraka";
            cpu = true;
            memory = true;
            uptime = true;
          };
        }
      ];

      services = [
        {
          Services = [
            {
              Navidrome = {
                icon = "sh-navidrome.svg";
                href = "https://navidrome.tail090b60.ts.net";
                widget = {
                  type = "navidrome";
                  url = "https://navidrome.tail090b60.ts.net";
                  user = "stalkingwolf";
                  token = "{{HOMEPAGE_VAR_NAVIDROME_TOKEN}}";
                  salt = "{{HOMEPAGE_VAR_NAVIDROME_SALT}}";
                };
              };
            }
            {
              Bookorbit = {
                icon = "bookorbit.png";
                href = "https://bookorbit.tail090b60.ts.net";
                widget = {
                  type = "bookorbit";
                  url = "https://bookorbit.tail090b60.ts.net";
                  key = "{{HOMEPAGE_VAR_BOOKORBIT_API_KEY}}";
                };
              };
            }
            {
              Karakeep = {
                icon = "karakeep.svg";
                href = "https://karakeep.tail090b60.ts.net";
                widget = {
                  type = "karakeep";
                  url = "https://karakeep.tail090b60.ts.net";
                  key = "{{HOMEPAGE_VAR_KARAKEEP_API_KEY}}";
                };
              };
            }
            {
              Spindle = {
                icon = "mdi-album-#D68E0D";
                href = "https://spindle.tail090b60.ts.net";
                widget = {
                  type = "customapi";
                  url = "https://spindle.tail090b60.ts.net/api/totals?range=30d";
                  headers.Authorization = "Bearer {{HOMEPAGE_VAR_SPINDLE_READ_TOKEN}}";
                  mappings = [
                    {
                      field = "plays";
                      label = "Plays";
                      format = "number";
                    }
                    {
                      field = "seconds";
                      label = "Listening";
                      format = "duration";
                    }
                    {
                      field = "avgPlaysPerActiveDay";
                      label = "Per day";
                      format = "float";
                    }
                  ];
                };
              };
            }
         ];
        }
        {
          Builder = [
            {
              "Nightly Build" = {
                icon = "mdi-cog-#D4D4D4";
                widget = {
                  type = "customapi";
                  url = "https://naraka.tail090b60.ts.net/build-report/report.json";
                  refreshInterval = 60000;
                  mappings = [
                    {
                      field = "status";
                      label = "Result";
                    }
                    {
                      field = "failedTargets";
                      label = "Failed";
                    }
                  ];
                };
              };
            }
          ];
        }
      ];

      settings = {
        theme = "dark";
        color = "slate";
        blockStyle = "refined";
        useEqualHeights = true;
        headerStyle = "clean";
        font = "plexData";
        background = {
          image = "/images/wallpaper.png";
          blur = "xs";
          opacity = 20;
        };
        layout = {
          Services = {
            style = "row";
            columns = 2;
          };
          Builds = {
            style = "row";
            columns = 1;
            disableCollapse = true;
          };
        };
        hideVersion = true;
        disableUpdateCheck = true;
        disableIndexing = true;
      };
    };
    systemd.services.tailscale-serve.serviceConfig.ExecStartPost = [
      "${lib.getExe config.services.tailscale.package} serve --bg --https=443 http://127.0.0.1:8082"
      "${lib.getExe config.services.tailscale.package} serve --bg --https=443 --set-path=/build-report /var/lib/build-report"
    ];

    systemd.services.homepage-dashboard.serviceConfig.BindReadOnlyPaths = [ "/var/lib/homepage-dashboard/images:${config.services.homepage-dashboard.package}/share/homepage/public/images" ];

  };

  flake.modules.nixos.services.imports = [ self.modules.nixos.homepage ];

  flake.modules.nixos.homepage-secrets = {
    security.nix-secrets.secrets = {
      homepage-env.recipients = [ "naraka" ];
    };
  };

  flake.modules.nixos.naraka-secrets.imports = [ self.modules.nixos.homepage-secrets ];
}
