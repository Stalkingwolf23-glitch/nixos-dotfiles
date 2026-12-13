{
  modules.home.terminal.eza = {
    programs.eza = {
      enable = true;
      enableZshIntegration = true;
      icons = "auto";
      extraOptions = [
        "--group-directories-first"
        "-1"
        "--short-nix"
        "--header"
      ];
    };
  };
}
