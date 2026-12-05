{
  description = "example";

  inputs = {
    # nixpkgs-unstable from the channel's tarball: updated once Hydra has built
    # it, served from the NixOS CDN, and fetched without GitHub's rate limits.
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      # Calls f with each system's packages and collects the results by system.
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: { });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [ ];
        };
      });

      checks = forAllSystems (pkgs: { });

      # `nix fmt` formats every .nix file.
      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
