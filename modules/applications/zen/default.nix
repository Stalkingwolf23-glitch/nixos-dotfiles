{
  pins = {
    zen-browser = {
      url = "https://github.com/0xc000022070/zen-browser-flake";
      ref = "beta";
      follows = {
        nixpkgs = "nixpkgs";
        home-manager = "home-manager";
      };
    };
    betterfox = {
      url = "https://github.com/yokoffing/Betterfox";
      flake = false;
    };
    catppuccin-zen-sine = {
      url = "https://github.com/Cole-Abbott/catppuccin-zen-sine";
      flake = false;
    };
  };

  modules.home.applications.zen = { inputs, ... }: {
    imports = [
      inputs.zen-browser.homeModules.beta
      ./_bookmarks.nix
      ./_extensions.nix
      ./_keybinds.nix
      ./_mods.nix
      ./_pins.nix
      ./_search-engine.nix
      ./_settings.nix
      ./_spaces.nix
      ./_userChrome.nix
      ./_userContent.nix
    ];

    programs.zen-browser.enable = true;
  };

  modules.nixos.preservation.zen-preservation = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [ ".config/zen" ];
    };
  };
}
