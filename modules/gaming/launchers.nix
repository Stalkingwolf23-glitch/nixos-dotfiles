{
  modules.nixos.gaming.launchers = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      r2modman
      faugus-launcher
    ];
  };

  modules.nixos.preservation.launcher-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/r2modman"
        ".config/r2modmanPlus-local"
        ".local/share/faugus-launcher"
        ".local/config/faugus-launcher"
        ".local/share/umu"
      ];
    };
  };
}
