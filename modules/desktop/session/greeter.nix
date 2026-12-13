{
  modules.nixos.compositor.greeter = {
    pkgs,
    user,
    ...
  }: {
    services.displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        user.default = "${user}";
        appearance = {
          hide_logo = true;
        };
        output.name = "DP-1";
        cursorTheme = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
        };
      };
    };

    security.pam.services.greetd.enableGnomeKeyring = true;
  };
}
