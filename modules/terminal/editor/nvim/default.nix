{
  pins = {
    nvf = {
      url = "https://github.com/NotAShelf/nvf";
      follows.nixpkgs = "nixpkgs";
    };
    alejandra = {
      url = "https://github.com/kamadorueda/alejandra";
      follows.nixpkgs = "nixpkgs";
    };
  };

  modules.nixos.terminal.nvim = { inputs, pkgs, ... }: {
    imports = [ inputs.nvf.nixosModules.default ];

    programs.nvf = {
      enable = true;
      defaultEditor = true;
      settings = {
        imports = [
          ./_settings.nix
          ./_keymap.nix
          ./_completion.nix
          ./_languages.nix
          ./_navigation.nix
          ./_todo.nix
          ./_git.nix
          ./_editing.nix
          ./_formatting.nix
          ./_search-replace.nix
          ./_ui.nix
        ];
        _module.args.alejandraPackage = inputs.alejandra.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };
    };
  };

  modules.nixos.preservation.nvim = {user, ...}: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".local/state/nvim"
        ".local/state/nvf"
      ];
    };
  };
}
