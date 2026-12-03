# Every configuration, by system: "nixos-<name>" is a NixOS system,
# "darwin-<name>" a nix-darwin system and "home-<name>" a Home Manager
# generation. CI builds each system's checks on a runner of that system and
# pushes them to the binary cache (.github/workflows/build.yml), so new entries
# are cached without touching CI. `nix flake check` builds them too.
#
# Defined here rather than in perSystem, so a configuration of a system that
# isn't in modules/flake/systems.nix (an Intel Mac, say) still gets its check.
{ config, lib, ... }:
let
  byName =
    prefix: build: configs:
    lib.mapAttrsToList (name: c: {
      ${c.pkgs.stdenv.hostPlatform.system}."${prefix}-${name}" = build c;
    }) configs;
in
{
  flake.checks = lib.foldl' lib.recursiveUpdate { } (
    byName "nixos" (c: c.config.system.build.toplevel) config.flake.nixosConfigurations
    ++ byName "darwin" (c: c.config.system.build.toplevel) config.flake.darwinConfigurations
    ++ byName "home" (c: c.activationPackage) config.flake.homeConfigurations
  );
}
