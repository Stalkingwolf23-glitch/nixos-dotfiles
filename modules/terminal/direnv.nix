{
  modules.home.terminal.direnv = {
    programs.direnv = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  modules.nixos.preservation.direnv = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/share/direnv" ];
    };
  };
}
