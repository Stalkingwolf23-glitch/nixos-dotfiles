{
  pins.nix-secrets = {
    url = "https://github.com/unnamed-systems/nix-secrets";
    follows.nixpkgs = "nixpkgs";
  };

  modules.nixos.naraka-secrets.base = { inputs, user, lib, ... }: {
    imports = [ inputs.nix-secrets.nixosModules.default ];

    security.nix-secrets = {
      enable = true;
      storage = ../../../secrets/naraka;
      identityPaths = [ "/var/lib/nix-secrets/naraka.txt" ];
      recipientAliases.naraka = lib.removeSuffix "\n" (builtins.readFile ../../../secrets/naraka/naraka.age.pub);
      defaultOwner = "${user}";
      defaultRecipients = [ "naraka" ];

      secrets = {
        signing-key = { };
      };
    };
  };
}
