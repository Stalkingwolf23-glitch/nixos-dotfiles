{
  modules.home.applications.misc = { pkgs, ... }: {
    home.packages = with pkgs; [
      # moonlight-qt # Just for streaming from laptop when needed
      wlr-randr
      pamixer
      pavucontrol
      wl-clipboard
      easyeffects
      libappindicator
      playerctl
      steamtinkerlaunch
      zathura
      zsh
      qimgv
      obsidian
    ];
  };

  modules.nixos.preservation.apps = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/obsidian"
        ".local/share/applications"
        ".config/qimgv"
      ];
    };
  };
}
