{ pkgs, lib, ... }: {
  vim = {
    utility.grug-far-nvim = {
      enable = true;
      setupOpts = {
        icons.fileIconsProvider = "mini.icons";
        engines.ripgrep.path = lib.getExe pkgs.ripgrep;
      };
    };

    keymaps = [
      {
        mode = [ "n" "x" ];
        key = "<leader>fR";
        action = ":GrugFar<CR>";
        desc = "Search and replace";
      }
    ];
  };
}
