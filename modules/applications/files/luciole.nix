{
  pins.luciole = {
    url = "https://github.com/noctalia-dev/luciole";
    ref = "cachix";
  };

  modules.home.applications.luciole = {inputs, ...}: {
    imports = [ inputs.luciole.homeModules.default ];

    nix.settings = {
      extra-substituters = [ "https://noctalia.cachix.org" ];
      extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
    };

    programs.luciole = {
      enable = true;
      settings.browser = {
          always_show_tab_bar = false;
          background_opacity = 0.9;
          color_scheme = "auto";
          corner_radius_scale = 0.75;
          typing_mode = "typeahead";
          directories_first = true;
          expandable_folders = true;
          grid_icon_size = 160;
          hidden_last = false;
          list_icon_size = 40;
          operations_button = "busy";
          remember_folder_views = true; 
          remember_recent = false;
          restore_last_window = true;
          show_backups = false;
          show_network = false;
          show_new_folder_button = false;
          show_preview = false;
          show_recent = false;
          show_sidebar = true;
          single_click_location_edit = true;
          single_window = true;
          sort_by = "name";
          sort_descending = false;
          thumbnail_policy = "all";
          view_mode = "grid";
      };
    };
  };

  modules.nixos.preservation.luciole = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".local/state/luciole"
        ".config/gtk-3.0"
      ];
    };
  };
}
