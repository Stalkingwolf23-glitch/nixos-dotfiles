{
  pins = {
    lanzaboote = {
      url = "https://github.com/nix-community/lanzaboote";
      ref = "v1.1.0";
      follows.nixpkgs = "nixpkgs";
    };
    bootvine = {
      url = "https://codeberg.org/wvhulle/bootvine";
      follows.nixpkgs = "nixpkgs";
    };
  };

  modules.nixos.cocytus-system.boot = {
    pkgs,
    lib,
    inputs,
    ...
  }: {
    imports = [
      inputs.lanzaboote.nixosModules.lanzaboote
      inputs.bootvine.nixosModules.default
    ];
    boot = {
      lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };

      loader = {
        systemd-boot = {
          enable = lib.mkForce false;
          editor = false;
          configurationLimit = 10;
          consoleMode = "max";
        };

        efi.canTouchEfiVariables = true;
        efi.efiSysMountPoint = "/boot";
        timeout = 5;
      };
    };
    environment.systemPackages = [ pkgs.sbctl ];
    services.bootvine.enable = true;

    systemd.services.wpa_supplicant = {
      requires = [ "sys-devices-virtual-misc-rfkill.device" ];
      after = [ "sys-devices-virtual-misc-rfkill.device" ];
    };
  };
}
