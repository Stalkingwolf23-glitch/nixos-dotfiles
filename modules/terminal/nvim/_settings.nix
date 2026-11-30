{ lib, ... }: {
  vim = {
    lineNumberMode = "relNumber";
    augroups = lib.mkAfter [ { name = "numbertoggle"; } ];
    autocmds = lib.mkAfter [
      {
        event = [ "BufEnter" "FocusGained" "InsertLeave" "WinEnter" ];
        group = "numbertoggle";
        command = ''if &nu && mode() != "i" | setlocal relativenumber | endif'';
      }
      {
        event = [ "BufLeave" "FocusLost" "InsertEnter" "WinLeave" ];
        group = "numbertoggle";
        command = "if &nu | setlocal norelativenumber | endif";
      }
      {
        event = [ "FileType" ];
        pattern = [ "nix" ];
        command = "setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2";
      }
    ];

    opts = {
      # cursor & gutter
      cursorline = true;
      cursorlineopt = "number";
      signcolumn = "yes";

      # scrolling
      scrolloff = 4;
      sidescrolloff = 8;
      wrap = true;
      linebreak = true;
      breakindent = true;
      smoothscroll = true;

      # indentation
      expandtab = false;
      tabstop = 4;
      shiftwidth = 4;
      softtabstop = -1;
      shiftround = true;
      autoindent = true;
      smartindent = true;

      # search & substitution
      inccommand = "split";
      wildmode = "longest:full,full";

      # window splits
      splitbelow = true;
      splitright = true;
      splitkeep = "screen";

      # explicit saves and visible markups
      confirm = true;
      autowrite = false;
      autowriteall = false;
      conceallevel = 0;
      clipboard = "unnamedplus";
    };
  };
}
