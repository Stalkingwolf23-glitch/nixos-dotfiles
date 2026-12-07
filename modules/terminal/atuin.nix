{
  modules.home.terminal.atuin = {
    programs.atuin = {
      enable = true;
      enableZshIntegration = true;
    };
  };

    modules.nixos.preservation.atuin = { user, ... }: {
      preservation.preserveAt."/persist".users.${user} = {
        directories = [ ".atuin" ];
      };
    };
}
