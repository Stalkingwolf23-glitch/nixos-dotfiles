{
  modules.nixos.desktop.networking = {
    programs.nm-applet = {
      enable = true;
      indicator = true;
    };
  };
}
