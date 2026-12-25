{
  modules.nixos.desktop.utils = { pkgs, ... }: {
    services.dbus = {
      enable = true;
      packages = [ pkgs.dconf ];
    };

    environment.systemPackages = with pkgs; [
      xdg-utils
      egl-wayland
      brightnessctl
      wlr-randr
      pamixer
      pavucontrol
      wl-clipboard
      playerctl
    ];

    programs.dconf.enable = true;

    services.xserver = {
      enable = true;
      xkb = {
        layout = "us";
        variant = "";
        options = "caps:escape";
      };
    };

    services.libinput.enable = true;

    programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
  };
}
