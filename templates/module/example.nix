# example: <what the feature is and why it's here, in a sentence or two>.
#
# A dendritic feature (README.md, Layout): this one flake-parts module
# configures `example` for every kind of machine it applies to, as
# flake.modules.<class>.example. Keep the parts the feature needs, delete the
# rest, then rename the file and every `example` to the feature's name.
#
# - nixos, darwin: the system part, off until a host sets
#   `example.enable = true`.
# - homeManager: the user part, on any machine with Home Manager, Linux
#   without NixOS and sandboxes included. It takes effect once a profile
#   (homeManager.core or homeManager.machine) lists it.
# - perSystem: a package for `nix run .#example`.
{ config, inputs, ... }:
let
  # The system part, the same module on NixOS and on the Macs: both have the
  # options it sets. An option that only one of them has (systemd on NixOS,
  # launchd on the Macs) goes in a module of that class alone.
  system =
    {
      config,
      lib,
      options,
      pkgs,
      ...
    }:
    {
      options.example.enable = lib.mkEnableOption "example";

      config = lib.mkIf config.example.enable (
        lib.mkMerge [
          {
            environment.systemPackages = [ pkgs.hello ];
          }

          # Optional Home Manager integration: turns the user part below on
          # for every user Home Manager manages on this machine. Their config
          # must include it already (through a profile). The test keeps the
          # module usable on a system without Home Manager.
          (lib.optionalAttrs (options ? home-manager) {
            home-manager.sharedModules = [ { example.enable = true; } ];
          })
        ]
      );
    };
in
{
  flake.modules.nixos.example = system;
  flake.modules.darwin.example = system;

  # Every NixOS host and Mac gets the option; it does nothing until a host
  # enables it. In a flake without nixos.base and darwin.base, delete these
  # and let hosts import the modules above by name.
  flake.modules.nixos.base.imports = [ config.flake.modules.nixos.example ];
  flake.modules.darwin.base.imports = [ config.flake.modules.darwin.example ];

  # The user part, optional. It has its own switch, so a profile can list it
  # for every machine and each one decides. For something every user should
  # have, drop the option and the mkIf.
  flake.modules.homeManager.example =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # A program whose flake has a Home Manager module takes it from there
      # (the input comes from this file's arguments, never specialArgs):
      # imports = [ inputs.example.homeManagerModules.default ];

      options.example.enable = lib.mkEnableOption "example for this user";

      config = lib.mkIf config.example.enable {
        home.packages = [ pkgs.hello ];
      };
    };

  # `nix run .#example` without Home Manager. Only when the program is
  # packaged in pkgs/ or this repo's config is the point (AGENTS.md); delete
  # it otherwise. CI builds and caches it as the check package-example.
  perSystem =
    { pkgs, ... }:
    {
      packages.example = pkgs.hello;
    };
}
