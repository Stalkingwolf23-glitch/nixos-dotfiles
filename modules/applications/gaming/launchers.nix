{
  modules.nixos.gaming.launchers = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      r2modman
      faugus-launcher
      steamtinkerlaunch
      moonlight-qt
    ];
  };

  modules.nixos.preservation.launcher = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/r2modman"
        ".config/r2modmanPlus-local"
        ".local/share/faugus-launcher"
        ".config/faugus-launcher"
        ".local/share/umu"
        ".config/Moonlight Game Streaming Project"
      ];
    };
  };
}
