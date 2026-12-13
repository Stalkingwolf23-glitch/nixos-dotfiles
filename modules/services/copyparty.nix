{ user, ... }: {
  modules.nixos.services.copyparty = {
    lib,
    pkgs,
    ...
  }: {
    users.users.copyparty = {
      isSystemUser = true;
      group = "copyparty";
    };
    users.groups.copyparty = {};
    systemd.services = {
      copyparty = {
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        serviceConfig = {
          User = "copyparty";
          Group = "copyparty";
          Restart = "on-failure";
          RestartSec = "5s";
          ExecStart = lib.escapeShellArgs [
            (lib.getExe pkgs.copyparty)
            "-i"
            "127.0.0.1"
            "-p"
            "3923"
            "-v"
            "/raurava:/raurava:rwmd"
          ];
        };
      };
    };
    systemd.tmpfiles.rules = [
      "A+ /raurava/music - - - - u:${user}:rwX,m::rwX,d:u:${user}:rwx,d:m::rwx"
      "A+ /raurava/general - - - - u:${user}:rwX,m::rwX,d:u:${user}:rwx,d:m::rwx"

      "A+ /raurava/music - - - - u:navidrome:r-X,d:u:navidrome:r-x"
    ];
    services.tailscale.localServe.copyparty = 3923;
  };
}
