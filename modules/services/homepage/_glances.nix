{ lib, ... }:
let
  glances = {
    type = "glances";
    url = "http://127.0.0.1:61208";
    version = 4;
  };
in {
  services.glances = {
    enable = true;
    port = 61208;
    extraArgs = [
      "--webserver"
      "--bind"
      "127.0.0.1"
    ];
  };
  services.homepage-dashboard = {
    services = [
      {
        Monitoring = [
          {
            CPU.widget = glances // {
              metric = "cpu";
              chartMax = 100;
            };
          }
          {
            Memory.widget = glances // {
              metric = "memory";
            };
          }
          {
            Process.widget = glances // {
              metric = "process";
            };
          }
        ];
      }
    ];

    settings.layout = lib.mkBefore [
      {
        Monitoring = {
          style = "row";
          columns = 3;
          header = false;
        };
      }
    ];
  };
}
