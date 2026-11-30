{ lib, ... }: {
  vim = {
    mini = {
      align.enable = true;
      comment.enable = true;
      pairs.enable = true;
      surround = {
        enable = true;
        setupOpts.mappings = {
          add = "gsa";
          delete = "gsd";
          find = "gsf";
          find_left = "gsF";
          highlight = "gsh";
          replace = "gsr";
          update_n_lines = "gsn";
        };
      };
      move.enable = true;
    };

    autocmds = [
      {
        event = [ "FileType" ];
        pattern = [ "nix" ];
        desc = "Type Nix multiline-string delimiters without single-quote pairing";
        callback = lib.generators.mkLuaInline ''
          function(event)
            vim.keymap.set("i", "'", "'", { buffer = event.buf })
          end
        '';
      }
    ];
  };
}
