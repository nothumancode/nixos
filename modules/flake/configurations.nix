# Flake outputs flake-parts doesn't declare itself (it has
# nixosConfigurations), so that several files can each add entries: the Macs
# in hosts/studio and hosts/mini, Home Manager in hosts/linux and
# hosts/sandbox.
{ flake-parts-lib, lib, ... }:
let
  configurations =
    description:
    lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
      inherit description;
    };
in
{
  options.flake = flake-parts-lib.mkSubmoduleOptions {
    darwinConfigurations = configurations "nix-darwin systems, by name.";
    homeConfigurations = configurations "Home Manager configurations, by name (\"<user>\" or \"<user>@<hostname>\").";
  };
}
