{ lib, config, ... }: {
  vim = {
    notes.todo-comments = {
      enable = true;
      setupOpts = {
        signs = false;
        highlight = {
          keyword = "fg";
          after = "";
        };
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>ft";
        lua = true;
        action = ''
          					function()
          						${lib.optionalString config.vim.lazy.enable ''
            							require("lz.n").trigger_load("todo-comments-nvim")
            						''}
          						Snacks.picker.todo_comments()
          					end
          				'';
        desc = "Find TODO comments";
      }
    ];
  };
}
