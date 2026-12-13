{
  modules.nixos.desktop.pipewire = {
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
    };
  };
}
