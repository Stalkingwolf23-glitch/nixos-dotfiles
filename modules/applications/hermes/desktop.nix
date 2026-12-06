{
  user,
  ...
}: {
  modules.nixos.applications.hermes-desktop = {
    pkgs,
    inputs,
    ...
  }: {
    nixpkgs.overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];
    environment.systemPackages = [ pkgs.llm-agents.hermes-desktop ];
  };

  modules.nixos.preservation.hermes-desktop-preservation = {
    preservation.preserveAt."/persist".users.${user}.directories = [
      ".config/Hermes"
      ".hermes"
    ];
  };
}
