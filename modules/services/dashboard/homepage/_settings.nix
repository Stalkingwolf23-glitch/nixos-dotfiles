{ lib, config, ... }: {
  services.homepage-dashboard.settings = {
    theme = "dark";
    color = "slate";
    blockStyle = "refined";
    useEqualHeights = true;
    headerStyle = "underlined";
    disableCollapse = true;
    font = "plexData";
    background = {
      image = "/images/wallpaper.png";
      blur = "xs";
      opacity = 20;
    };
    hideVersion = true;
    disableUpdateCheck = true;
    disableIndexing = true;
  };

  systemd.services.tailscale-serve.serviceConfig.ExecStartPost = [
    "${lib.getExe config.services.tailscale.package} serve --bg --https=443 http://127.0.0.1:8082"
    "${lib.getExe config.services.tailscale.package} serve --bg --https=443 --set-path=/build-report /var/lib/build-report"
  ];

  systemd.services.homepage-dashboard.serviceConfig.BindReadOnlyPaths = [ "/var/lib/homepage-dashboard/images:${config.services.homepage-dashboard.package}/share/homepage/public/images" ];
}
