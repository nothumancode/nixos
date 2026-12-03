# Programs from Home Manager modules as packages, so `nix run .#<name>` (or
# `nix run github:nothumancode/nixos#<name>` on any machine with Nix) runs
# them with this config and without Home Manager. perSystem gets homeConfig,
# which evaluates Home Manager with just the given modules for a placeholder
# user. Nothing is activated: a package takes the program and the files Home
# Manager would link into $HOME (config.home-files) and hands the files to the
# program in a wrapper. The packages are defined beside their modules
# (modules/home/pi.nix, modules/home/neovim).
#
# CI builds each package (checks "package-<name>") and pushes it to the binary
# cache, so `nix run` mostly downloads. The sandbox image is left out: its own
# workflow publishes it.
{ inputs, lib, ... }:
{
  perSystem =
    { config, pkgs, ... }:
    {
      _module.args.homeConfig =
        modules:
        (inputs.home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = modules ++ [
            {
              home.username = "nix-run";
              home.homeDirectory = "/var/empty";
              home.stateVersion = "26.05";
            }
          ];
        }).config;

      checks = lib.mapAttrs' (name: lib.nameValuePair "package-${name}") (
        removeAttrs config.packages [ "sandbox-image" ]
      );
    };
}
