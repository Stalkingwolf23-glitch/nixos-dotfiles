{
  pins.nix-secrets = {
    url = "https://github.com/unnamed-systems/nix-secrets";
    follows.nixpkgs = "nixpkgs";
  };

  modules.nixos.cocytus-secrets.base = { inputs, config, user, lib, ... }: {
    imports = [ inputs.nix-secrets.nixosModules.default ];

    security.nix-secrets = {
      enable = true;
      storage = ../../../../secrets/cocytus;
      identityPaths = [ "/persist/secrets/age/cocytus.txt" ];
      recipientAliases.cocytus = lib.removeSuffix "\n" (builtins.readFile ../../../../secrets/cocytus/cocytus.age.pub);
      defaultOwner = "${user}";
      defaultRecipients = [ "cocytus " ];

      secrets = {
        github_token = { };
        password_hash = { };
        ssh_id_ed25519 = { mode = "0600"; };
      };
    };
    programs.ssh.extraConfig = ''
      Host github.com
        IdentityFile ${config.security.nix-secrets.secrets.ssh_id_ed25519.path}
    '';
    nix.extraOptions = "!include ${config.security.nix-secrets.secrets.github_token.path}";
  };
}
