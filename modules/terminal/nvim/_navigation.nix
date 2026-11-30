{ lib, config, ... }:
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
          actions = {
            flash = lib.generators.mkLuaInline ''
              function(picker)
                ${lib.optionalString config.vim.lazy.enable ''
                  require("lz.n").trigger_load("flash-nvim")
                ''}
                require("flash").jump({
                  pattern = "^",
                  label = { after = { 0, 0 } },
                  search = {
                    mode = "search",
                    exclude = {
                      function(win)
                        return vim.bo[vim.api.nvim_win_get_buf(win)].filetype
                          ~= "snacks_picker_list"
                      end,
                    },
                  },
                  action = function(match)
                    local idx = picker.list:row2idx(match.pos[1])
                    picker.list:_move(idx, true, true)
                  end,
                })
              end
            '';
            trouble_open = lib.generators.mkLuaInline ''
              function(picker)
                ${lib.optionalString config.vim.lazy.enable ''
                  require("lz.n").trigger_load("trouble")
                ''}
                require("trouble.sources.snacks").open(picker)
              end
            '';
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
        key = "<leader>fg";
		lua = true;
		action = ''
			function()
				Snacks.picker.git_files({ cwd = ${root} })
			end
		'';
        desc = "Find Git files";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>lua Snacks.picker.buffers()<CR>";
        desc = "Buffers";
      }
      {
        mode = "n";
        key = "<leader>fs";
		lua = true;
		action = ''
			function()
				Snacks.picker.smart({ cwd = ${root} })
			end
		'';
        desc = "Smart file search";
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
        mode = ["n" "x"];
        key = "<leader>fc";
        action = "<cmd>lua Snacks.picker.grep_word()<CR>";
        desc = "Search word or selection";
      }
      {
        mode = "n";
        key = "<leader>fB";
        action = "<cmd>lua Snacks.picker.grep_buffers()<CR>";
        desc = "Search open buffers";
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
        key = "<leader>fy";
        action = "<cmd>lua Snacks.picker.lsp_symbols()<CR>";
        desc = "Document symbols";
      }
      {
        mode = "n";
        key = "<leader>fY";
        action = "<cmd>lua Snacks.picker.lsp_workspace_symbols()<CR>";
        desc = "Workspace symbols";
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
        key = "<leader>f/";
        action = "<cmd>lua Snacks.picker.search_history()<CR>";
        desc = "Search history";
      }
      {
        mode = "n";
        key = "<leader>fr";
        action = "<cmd>lua Snacks.picker.registers()<CR>";
        desc = "Registers";
      }
      {
        mode = "n";
        key = "<leader>fm";
        action = "<cmd>lua Snacks.picker.marks()<CR>";
        desc = "Marks";
      }
      {
        mode = "n";
        key = "<leader>fj";
        action = "<cmd>lua Snacks.picker.jumps()<CR>";
        desc = "Jumps";
      }
      {
        mode = "n";
        key = "<leader>fq";
        action = "<cmd>lua Snacks.picker.qflist()<CR>";
        desc = "Quickfix list";
      }
      {
        mode = "n";
        key = "<leader>fu";
        action = "<cmd>lua Snacks.picker.undo()<CR>";
        desc = "Undo history";
      }
      {
        mode = "n";
        key = "<leader>f<CR>";
        action = "<cmd>lua Snacks.picker.resume()<CR>";
        desc = "Resume picker";
      }
    ];
  };
}
