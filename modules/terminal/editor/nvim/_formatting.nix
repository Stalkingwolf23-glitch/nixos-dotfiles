{ pkgs, lib, alejandraPackage, ... }: {
  vim = {
    formatter.conform-nvim = {
      enable = true;
      presets = {
        alejandra.enable = true;
        stylua.enable = true;
        shfmt.enable = true;
        mdformat.enable = true;
      };
      setupOpts = {
        formatters_by_ft = {
          nix = [ "alejandra" ];
          lua = [ "stylua" ];
          sh = [ "shfmt" ];
          markdown = [ "mdformat" ];
        };
        formatters.alejandra = {
          prepend_args = [
            "--experimental-config"
            (toString (pkgs.writeText "alejandra.toml" ''
              space_around_brackets = true
              let_on_new_line = true
              preserve_one_line_attr_sets = true
              if_then_on_one_line = true
            ''))
          ];
          command = lib.mkForce (lib.getExe alejandraPackage);
        };
        # If errors out, drop this chunk
        formatters.stylua.range_args =
          lib.mkForce (lib.generators.mkLuaInline ''
            function(self, ctx)
              local args = self.args(self, ctx)
              assert(args[#args] == "-", "StyLua arguments changed: expected trailing stdin marker '-'")
              local first, last = require("conform.util").get_offsets_from_range(ctx.buf, ctx.range)
              for _, arg in ipairs({ "--range-start", tostring(first), "--range-end", tostring(last) }) do
                table.insert(args, #args, arg)
              end
              return args
            end
          '');
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>f=";
        action = "<cmd>lua require('conform').format({ async = false })<CR>";
        desc = "Format buffer";
      }
    ];
  };
}
