{ self, inputs, user, ... }: 
let
  inherit (builtins) attrValues;
in {
  modules.nixos.hosts.naraka = { config, ... }: {
    imports =
         attrValues self.modules.nixos.common
      ++ attrValues self.modules.nixos.networking
      ++ attrValues self.modules.nixos.services
      ++ attrValues self.modules.nixos.naraka-secrets
      ++ [
        self.modules.nixos.users.user
        self.modules.nixos.boot.x86-boot
        self.modules.nixos.naraka.disko
        self.modules.nixos.naraka.drives
        self.modules.nixos.build.builder
      ];
    system.stateVersion = "26.11";
    networking.hostName = "naraka";
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
      };
    };

    users.users.${user} = {
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBgaw6BukZP98yFopZ0pQMOh/JoP/CSBb+X/jwlPFhTt stalkingwolf@cocytus"
      ];
      linger = true;
    };
    security.sudo.wheelNeedsPassword = false;
    boot.kernelParams = [ "zfs.zfs_arc_max=2147483648" ];
    zramSwap.enable = true;

    nix.settings.secret-key-files = [ config.security.nix-secrets.secrets.signing-key.path ];
  };

  nixosConfigurations.naraka = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs user; };
    modules = [
      self.modules.nixos.hosts.naraka
      {
        home-manager.users.${user} = {
          imports = [ self.modules.home.openclaw ];
          home.stateVersion = "26.11";
        };
      }
    ];
  };
}
