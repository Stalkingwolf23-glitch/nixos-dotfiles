{
  modules.home.compositor.noctalia = {
    imports = [ ./_settings.nix ];

    programs.noctalia = {
      enable = true;
    };
  };

  modules.nixos.preservation.noctalia = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/state/noctalia" ];
    };
  };
}
