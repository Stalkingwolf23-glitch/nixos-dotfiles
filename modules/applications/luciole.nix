{self,...}: {
  pins.luciole = {
    url = "https://github.com/noctalia-dev/luciole";
    ref = "cachix";
  };

  flake.modules.homeManager.luciole = {inputs, ...}: {
    imports = [ inputs.luciole.homeModules.default ];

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

  flake.modules.homeManager.applications.imports = [self.modules.homeManager.luciole];

  flake.modules.nixos.luciole-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".local/state/luciole" ];
    };
  };

  flake.modules.nixos.preservation.imports = [ self.modules.nixos.luciole-preservation ];
}
