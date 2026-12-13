{
  vim = {
    binds.whichKey = {
      enable = true;
      setupOpts.spec = [
        {
          "@1" = "<leader>f";
          group = "Find / search";
          mode = [ "n" "x" ];
        }
        {
          "@1" = "<leader>b";
          group = "Buffers";
        }
        {
          "@1" = "<leader>bm";
          group = "Move buffer";
        }
        {
          "@1" = "<leader>bs";
          group = "Sort buffers";
        }
        {
          "@1" = "<leader>h";
          group = "Git hunks";
          mode = [ "n" "x" ];
        }
        {
          "@1" = "<leader>c";
          group = "Git conflicts";
        }
        {
          "@1" = "<leader>l";
          group = "LSP";
        }
        {
          "@1" = "<leader>lw";
          group = "Workspace";
        }
        {
          "@1" = "<leader>x";
          group = "Trouble";
        }
        {
          "@1" = "<leader>t";
          group = "Toggles / TODO";
        }
        {
          "@1" = "gs";
          group = "Surround";
          mode = [ "n" "x" ];
        }
      ];
    };
    ui.borders.plugins.which-key = {
      enable = true;
      style = "rounded";
    };

    keymaps =
      [
        {
          mode = "x";
          key = "p";
          action = "P";
          desc = "Paste without replacing clipboard";
        }
        {
          mode = "x";
          key = "P";
          action = "p";
          desc = "Paste without replacing clipboard";
        }

        {
          mode = "n";
          key = "<Esc>";
          action = "<cmd>nohlsearch<CR><Esc>";
          desc = "Clear search highlights";
        }
      ]
      ++ map (key: {
        mode = [ "n" "x" ];
        inherit key;
        action = ''"_${key}'';
        desc = "Delete/change without yanking";
      }) [ "d" "D" "c" "C" ];
  };
}
