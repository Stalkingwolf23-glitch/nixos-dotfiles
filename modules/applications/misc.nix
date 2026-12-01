{ self, ... }: {
  flake.modules.homeManager.misc = { pkgs, ... }: {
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

  flake.modules.homeManager.applications.imports = [ self.modules.homeManager.misc ];

  flake.modules.nixos.apps-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/obsidian"
        ".local/share/applications"
      ];
      files = [];
    };
  };

  flake.modules.nixos.preservation.imports = [ self.modules.nixos.apps-preservation ];
}
