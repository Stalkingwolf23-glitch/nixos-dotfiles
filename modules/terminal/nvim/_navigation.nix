let
  root = ''
    (function()
        local file = vim.api.nvim_buf_get_name(0)
        if vim.bo.buftype ~= "" or file == "" then
          return vim.fn.getcwd()
      end
        return vim.fs.root(0, ".git")
          or vim.fs.root(0, "flake.nix")
          or vim.fs.dirname(file)
      end)()
  '';
in {
  vim = {
    utility.snacks-nvim = {
      enable = true;
      setupOpts = {
        input.enabled = true;
        notifier.enabled = true;
        notifier.timeout = 3000;
        bigfile.enabled = true;
        quickfile.enabled = true;
        scroll.enabled = true;
        picker = {
          enabled = true;
          ui_select = true;
          win.input.keys = {
            "<a-s>" = {
              "@1" = "flash";
              mode = [ "n" "i" ];
            };
            "<a-t>" = {
              "@1" = "trouble_open";
              mode = [ "n" "i" ];
            };
          };
        };
      };
    };

    utility.motion.flash-nvim = {
      enable = true;
      mappings = {
        treesitter = "S";
        treesitter_search = "R";
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>ff";
        lua = true;
        action = ''
          function()
            Snacks.picker.files({ cwd = ${root} })
          end
        '';
        desc = "Find files";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>lua Snacks.picker.buffers()<CR>";
        desc = "Buffers";
      }
      {
        mode = "n";
        key = "<leader>fo";
        action = "<cmd>lua Snacks.picker.recent()<CR>";
        desc = "Recent files";
      }
      {
        mode = "n";
        key = "<leader>fw";
        lua = true;
        action = ''
          function()
            Snacks.picker.grep({ cwd = ${root} })
          end
        '';
        desc = "Search file contents";
      }
      {
        mode = [ "n" "x" ];
        key = "<leader>fc";
        action = "<cmd>lua Snacks.picker.grep_word()<CR>";
        desc = "Search word or selection";
      }
      {
        mode = "n";
        key = "<leader>fB";
        action = "<cmd>lua Snacks.picker.grep_buffers()<CR>";
        desc = "Search buffers";
      }
      {
        mode = "n";
        key = "<leader>fd";
        action = "<cmd>lua Snacks.picker.diagnostics()<CR>";
        desc = "Diagnostics";
      }
      {
        mode = "n";
        key = "<leader>fD";
        action = "<cmd>lua Snacks.picker.diagnostics_buffer()<CR>";
        desc = "Buffer diagnostics";
      }
      {
        mode = "n";
        key = "<leader>fh";
        action = "<cmd>lua Snacks.picker.help()<CR>";
        desc = "Help";
      }
      {
        mode = "n";
        key = "<leader>fk";
        action = "<cmd>lua Snacks.picker.keymaps()<CR>";
        desc = "Keymaps";
      }
      {
        mode = "n";
        key = "<leader>fC";
        action = "<cmd>lua Snacks.picker.commands()<CR>";
        desc = "Commands";
      }
      {
        mode = "n";
        key = "<leader>f:";
        action = "<cmd>lua Snacks.picker.command_history()<CR>";
        desc = "Command history";
      }
      {
        mode = "n";
        key = "<leader>fu";
        action = "<cmd>lua Snacks.picker.undo()<CR>";
        desc = "Undo history";
      }
    ];
  };
}
