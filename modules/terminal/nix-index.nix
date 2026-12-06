{
  inputs,
  ...
}: {
  pins.nix-index-database = {
    url = "https://github.com/nix-community/nix-index-database";
    follows.nixpkgs = "nixpkgs";
  };

  modules.home.terminal.nix-index = {
    imports = [ inputs.nix-index-database.homeModules.default ];

    programs.nix-index-database.comma.enable = true;
  };
}
