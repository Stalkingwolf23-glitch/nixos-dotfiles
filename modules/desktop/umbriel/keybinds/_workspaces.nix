{
  programs.umbriel.settings.keybinds = {
    "Mod+Up" = {
      action = "workspace-previous";
      cooldown_ms = 150;
    };
    "Mod+Down" = {
      action = "workspace-next";
      cooldown_ms = 150;
    };
    "Mod+Left" = "window-focus-left";
    "Mod+Right" = "window-focus-right";

    "Mod+K" = {
      action = "workspace-previous";
      cooldown_ms = 150;
    };
    "Mod+J" = {
      action = "workspace-next";
      cooldown_ms = 150;
    };
    "Mod+H" = "window-focus-left";
    "Mod+L" = "window-focus-right";

    "Mod+Ctrl+K" = {
      action = "column-move-to-workspace-previous";
      cooldown_ms = 150;
    };
    "Mod+Ctrl+J" = {
      action = "column-move-to-workspace-next";
      cooldown_ms = 150;
    };
    "Mod+Ctrl+H" = "column-move-left";
    "Mod+Ctrl+L" = "column-move-right";

    "Mod+1" = "workspace-switch --index 1";
    "Mod+2" = "workspace-switch --index 2";
    "Mod+3" = "workspace-switch --index 3";
    "Mod+4" = "workspace-switch --index 4";
    "Mod+5" = "workspace-switch --index 5";
    "Mod+6" = "workspace-switch --index 6";
    "Mod+7" = "workspace-switch --index 7";
    "Mod+8" = "workspace-switch --index 8";
    "Mod+9" = "workspace-switch --index 9";

    "Mod+Ctrl+1" = "column-move-to-workspace --index 1";
    "Mod+Ctrl+2" = "column-move-to-workspace --index 2";
    "Mod+Ctrl+3" = "column-move-to-workspace --index 3";
    "Mod+Ctrl+4" = "column-move-to-workspace --index 4";
    "Mod+Ctrl+5" = "column-move-to-workspace --index 5";
    "Mod+Ctrl+6" = "column-move-to-workspace --index 6";
    "Mod+Ctrl+7" = "column-move-to-workspace --index 7";
    "Mod+Ctrl+8" = "column-move-to-workspace --index 8";
    "Mod+Ctrl+9" = "column-move-to-workspace --index 9";

    "Mod+WheelDown" = {
      action = "workspace-next";
      cooldown_ms = 150;
    };
    "Mod+WheelUp" = {
      action = "workspace-previous";
      cooldown_ms = 150;
    };
    "Mod+WheelLeft" = "window-focus-left";
    "Mod+WheelRight" = "window-focus-right";
    "Mod+MouseMiddle" = "layout-scroll-drag";

    "Mod+Tab" = "output-focus-next";
    "Mod+Ctrl+Tab" = "window-move-to-output-next";
  };
}
