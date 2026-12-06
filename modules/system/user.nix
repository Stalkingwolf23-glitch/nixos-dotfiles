{ self, inputs, user, ... }: {
  modules.nixos.users.user = {
    imports = [ inputs.home-manager.nixosModules.default ];

    users.users.${user}.isNormalUser = true;

    home-manager = {
      useUserPackages = true;
      extraSpecialArgs = { inherit inputs user; };

      users.${user} = {
        imports = builtins.attrValues self.modules.home.terminal;

        home = {
          username = user;
          homeDirectory = "/home/${user}";
        };
      };
    };
  };
}
