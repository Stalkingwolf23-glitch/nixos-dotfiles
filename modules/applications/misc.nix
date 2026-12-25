{
  modules.home.applications.misc = { pkgs, ... }: {
    home.packages = with pkgs; [
      easyeffects
      libappindicator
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
