{ lib, ... }: {
  vim = {
    theme = {
      enable = true;
      name = "catppuccin";
      style = "mocha";
      transparent = true;
    };

    highlight = {
      LineNr.fg = "#6c7086";
      CursorLine.bg = "#313244";
      CursorLineNr = {
        fg = "#89b4fa";
        bold = true;
      };
      Comment.fg = "#a6adc8";
      NonText.fg = "#9399b2";
      Whitespace.fg = "#9399b2";

      DiagnosticError.fg = "#f38ba8";
      DiagnosticWarn.fg = "#f9e2af";
      DiagnosticInfo.fg = "#89dceb";
      DiagnosticHint.fg = "#b4befe";
      DiagnosticVirtualTextError.link = "DiagnosticError";
      DiagnosticVirtualTextWarn.link = "DiagnosticWarn";
      DiagnosticVirtualTextInfo.link = "DiagnosticInfo";
      DiagnosticVirtualTextHint.link = "DiagnosticHint";
      MiniCursorword.underline = true;
      MiniCursorwordCurrent.underline = true;
    };

    mini = {
      icons.enable = true;
      cursorword.enable = true;
      indentscope = {
        enable = true;
        setupOpts.symbol = "│";
      };
    };

    pluginRC.mini-icons-compat = lib.nvim.dag.entryBetween [ "lualine" "nvimBufferline" ] [ "mini-icons" ] ''
      		require("mini.icons").mock_nvim_web_devicons()
    '';

    statusline.lualine.enable = true;
    ui = {
      noice = {
        enable = true;
        setupOpts = {
          lsp.signature.enabled = false;
          popupmenu.enabled = false;
        };
      };
      dropbar-nvim.enable = true;
    };

    tabline.nvimBufferline = {
      enable = true;
      mappings = {
        cycleNext = "]b";
        cyclePrevious = "[b";
        closeCurrent = "<leader>q";
      };
      setupOpts.options = {
        mode = "buffers";
        numbers = "none";
        separator_style = "thin";
        sort_by = "insert_after_current";

        show_buffer_close_icons = true;
        show_close_icon = false;
        hover.enabled = true;

        get_element_icon = lib.generators.mkLuaInline ''
          function(element)
            return require("mini.icons").get("file", element.path)
          end
        '';
      };
    };

    ui.nvim-highlight-colors = {
      enable = true;
      setupOpts = {
        render = "virtual";
        virtual_symbol = "■";
        virtual_symbol_position = "inline";
        enable_named_colors = false;
        enable_tailwind = false;
      };
    };
    utility.snacks-nvim.setupOpts.dashboard = {
      enabled = true;
      preset.header = ''
         ██▓   ▓█████▄▄▄█████▓  ██░ ██ ▓█████
        ▓██▒   ▓█   ▀▓  ██▒ ▓▒▒▓██░ ██ ▓█   ▀
        ▒██░   ▒███  ▒ ▓██░ ▒░░▒██▀▀██ ▒███
        ▒██░   ▒▓█  ▄░ ▓██▓ ░  ░▓█ ░██ ▒▓█  ▄
        ░██████░▒████  ▒██▒ ░  ░▓█▒░██▓░▒████
        ░ ▒░▓  ░░ ▒░   ▒ ░░     ▒ ░░▒░▒░░ ▒░
        ░ ░ ▒   ░ ░      ░      ▒ ░▒░ ░ ░ ░
          ░ ░     ░    ░ ░      ░  ░░ ░   ░
            ░     ░             ░  ░  ░   ░
      '';

      sections = [
        { section = "header"; }
        {
          section = "keys";
          gap = 1;
          padding = 1;
        }
        { footer = "Insert Quote here"; }
      ];
    };
  };
}
