{
  modules.home.terminal.tools = { pkgs, ... }: {
    home.packages = with pkgs; [
      gallery-dl
      cava
      zip
      unzip
      rsync
      ripgrep
      megatools
      trash-cli
      scrcpy
      unrar-free
      rich-cli
      jq
      playerctl
      duf
      nix-search-tv
      lazygit
      smartmontools
      evtest
      btop
      bat
      moor
      nix-tree
    ];

    programs.tealdeer = {
      enable = true;
      settings.updates.auto_update = true;
    };

    programs.atuin = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  modules.nixos.preservation.tools-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/state/lazygit" ];
    };
  };
}
