{
  services.homepage-dashboard = {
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
              # widget = {
              #   type = "bookorbit";
              #   url = "https://bookorbit.tail090b60.ts.net";
              #   key = "{{HOMEPAGE_VAR_BOOKORBIT_API_KEY}}";
              # };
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
          {
            Openclaw = {
              icon = "sh-openclaw.svg";
              href = "https://openclaw.tail090b60.ts.net/";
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
                  {
                    field = "pins";
                    label = "Pins Updated";
                    format = "size";
                    remap = [{
                      value = null;
                      to = [];
                    }];
                  }
                ];
              };
            };
          }
        ];
      }
    ];
    settings.layout = [
      {
        Services = {
          style = "row";
          columns = 2;
        };
      }
      {
        Builds = {
          style = "row";
          columns = 1;
        };
      }
    ];
  };
}
