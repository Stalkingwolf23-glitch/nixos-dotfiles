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
  };

  modules.nixos.preservation.tools = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/state/lazygit" ];
    };
  };
}
