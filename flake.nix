{
  description = "Wuwu's personal nixOS configuration for a single user";

  outputs = { self, ... }:
    let
      inputs = (import ./.pnix {}) // { inherit self; };
      inherit (inputs.nixpkgs) lib;
      user = "stalkingwolf";

      files = lib.filter (
        p: lib.hasSuffix ".nix" p && !lib.hasInfix "/_" p
      ) (map toString (lib.filesystem.listFilesRecursive ./modules));
    in
      removeAttrs (
        lib.foldl' lib.recursiveUpdate {} (
          map (
            file:
            lib.toFunction (import file) { inherit inputs self lib user; }
          ) files
        )
      ) [ "pins" ];
}
