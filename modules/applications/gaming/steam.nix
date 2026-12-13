{
  modules.nixos.gaming.steam = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      wineWow64Packages.base
      winetricks
      protontricks
      samrewritten
    ];

    environment.sessionVariables = {
      R2MOD_INSTALL_DIR = "/mnt/osiris/Games/Steam/steamapps/common/Risk of Rain 2";
      R2MOD_COMPAT_DIR = "/mnt/osiris/Games/Steam/steamapps/compatdata/632360";
    };

    programs.steam = {
      enable = true;
      package = pkgs.steamWithMillennium.override {
        extraEnv = {
          MANGOHUD = "1";
          PROTON_DXVK_LOWLATENCY = "1";
          PROTON_DISCORD_BRIDGE = "1";
          PROTON_PREFER_SDL = "1";
          DXVK_CONFIG = "dxvk.latencySleep = True; dxgi.maxFrameRate = 179 d3d9.maxFrameRate = 179";
          VKD3D_FRAME_RATE = "179";
        };
      };
      extraPackages = with pkgs; [ gamescope-wsi ];
      extraCompatPackages = with pkgs; [ dwproton-bin ];
    };

    programs.gamescope = {
      enable = true;
      capSysNice = false;
    };
  };

  modules.nixos.preservation.steam = { user, ... }: {
    preservation.preserveAt."/persist".users.${user} = {
      directories = [
        ".local/share/Steam"
        ".local/share/Tabletop Simulator"

        ".config/millennium"
        ".local/share/millennium/plugins"
      ];
    };
  };
}
