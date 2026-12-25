{ self, inputs, user, ... }:
let
  inherit (builtins) attrValues;
in {
  modules.nixos.hosts.cocytus = { config, pkgs, ... }: {
    imports =
      attrValues self.modules.nixos.preservation
      ++ attrValues self.modules.nixos.common
      ++ attrValues self.modules.nixos.security
      ++ attrValues self.modules.nixos.desktop
      ++ attrValues self.modules.nixos.compositor
      ++ attrValues self.modules.nixos.gaming
      ++ attrValues self.modules.nixos.networking
      ++ attrValues self.modules.nixos.cocytus-secrets
      ++ attrValues self.modules.nixos.secrets
      ++ attrValues self.modules.nixos.cocytus-system
      ++ [
        self.modules.nixos.users.user
        self.modules.nixos.cocytus.hardware
        self.modules.nixos.cocytus.disko
        self.modules.nixos.cocytus.drives
        self.modules.nixos.cocytus.hardware-configuration
        self.modules.nixos.terminal.nvim
      ];

    system.stateVersion = "25.05";

    networking = {
      hostName = "cocytus";
      firewall.allowedTCPPorts = [ 22000 ];
      firewall.allowedUDPPorts = [ 22000 21027 ];
      interfaces.eno1.wakeOnLan.enable = true;
    };

    programs.ssh.knownHosts."naraka-tailscale" = {
        hostNames = [ "naraka" ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO9DoPTce3HBAbWytU53l/8R/qJEieCz7+SVHZqaLk8x";
      };

    users.users.${user} = {
      hashedPasswordFile = config.security.nix-secrets.secrets.password_hash.path;
      extraGroups = [
        "networkmanager"
        "wheel"
        "input"
        "hermes"
      ];
    };
    nix.settings = {
      trusted-users = [ "@wheel" ];
      extra-trusted-public-keys = [ "naraka-1:yLPT2brutnHB2iKlRhxuLJS3m1p05hrUZtgT+wpa3J0=" ];
    };
    environment.systemPackages = [ pkgs.home-manager ];
  };
  nixosConfigurations.cocytus = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs user; };
    modules = [
      self.modules.nixos.hosts.cocytus
      {
        home-manager = {
          users.${user} = self.modules.home.hosts.cocytus;
          backupFileExtension = "backup";
        };
      }
    ];
  };
}
