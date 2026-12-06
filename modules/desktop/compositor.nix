{
  modules.nixos.compositor.options = { lib, ... }: {
    options.compositor = lib.mkOption {
      type = lib.types.enum [
        "hyprland"
        "niri"
        "umbriel"
      ];
      default = "umbriel";
      description = "The compositor to enable.";
    };
  };

  modules.home.compositor.options = { lib, ... }: {
    options.compositor = lib.mkOption {
      type = lib.types.enum [
        "hyprland"
        "niri"
        "umbriel"
      ];
      default = "umbriel";
      description = "The compositor to configure.";
    };
  };
}
