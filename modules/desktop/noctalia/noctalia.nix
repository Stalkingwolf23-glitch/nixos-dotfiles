{
  modules.home.compositor.noctalia = {
    imports = [ ./_settings.nix ];

    programs.noctalia = {
      enable = true;
    };
  };

  modules.nixos.preservation.noctalia-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/state/noctalia" ];
    };
  };
}
