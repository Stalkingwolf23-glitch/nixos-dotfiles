{
  modules.home.music.nicotine = { pkgs, ... }: {
    home.packages = [ pkgs.nicotine-plus ];
  };

  modules.nixos.preservation.nicotine = { user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".config/nicotine"
        ".local/share/nicotine"
      ];
    };
  };
}
