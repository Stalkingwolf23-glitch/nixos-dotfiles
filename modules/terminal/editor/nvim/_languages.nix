{ pkgs, ... }: {
  vim = {
    treesitter = {
      enable = true;
      grammars = with pkgs.vimPlugins.nvim-treesitter.grammarPlugins; [
        nix
        bash
        lua
        json
        yaml
        toml
        markdown
        markdown_inline
        rust
      ];
    };
    lsp = {
      enable = true;
      inlayHints.enable = true;
      trouble = {
        enable = true;
        setupOpts.focus = true;
      };

      presets = {
        nixd.enable = true;
        lua-language-server.enable = true;
        bash-language-server.enable = true;
        vscode-json-language-server.enable = true;
        yaml-language-server.enable = true;
        taplo.enable = true;
        marksman.enable = true;
        rust-analyzer.enable = true;
      };

      servers = {
        nixd.filetypes = [ "nix" ];
        lua-language-server.filetypes = [ "lua" ];
        bash-language-server.filetypes = [ "sh" "bash" ];
        vscode-json-language-server.filetypes = [ "json" "jsonc" ];
        yaml-language-server.filetypes = [ "yaml" "yaml.docker-compose" "yaml.gitlab" ];
        taplo.filetypes = [ "toml" ];
        marksman.filetypes = [ "markdown" "markdown.mdx" ];
        rust-analyzer.filetypes = [ "rust" ];

        nixd.settings.nixd = {
          nixpkgs.expr = ''(builtins.getFlake "/home/stalkingwolf/local/nixos").nixosConfigurations.cocytus.pkgs'';
          options = {
            nixos.expr = ''(builtins.getFlake "/home/stalkingwolf/local/nixos").nixosConfigurations.cocytus.options'';
            home-manager.expr = ''(builtins.getFlake "/home/stalkingwolf/local/nixos").nixosConfigurations.cocytus.options.home-manager.users.type.getSubOptions []'';
          };
        };
        lua-language-server.settings.Lua = {
          runtime.version = "LuaJIT";
          diagnostics.globals = [ "vim" ];
          workspace.checkThirdParty = false;
        };
      };
    };

    diagnostics = {
      enable = true;
      config = {
        virtual_text = {
          spacing = 2;
          prefix = "●";
        };
        underline = true;
        signs = true;
        severity_sort = true;
        update_in_insert = true;
      };
    };
  };
}
