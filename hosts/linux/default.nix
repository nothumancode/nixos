# Home Manager on its own, for Linux machines that don't run NixOS:
# homeManager.machine plus homeManager.standalone.
#
# `nh home switch` and `home-manager switch --flake ~/nixos` pick
# "<user>@<hostname>" if it exists and fall back to "<user>". Add a
# per-machine entry for a different architecture or username, or for
# machine-specific settings, e.g.
#   "rodat@pi" = home { system = "aarch64-linux"; };   # with the system in modules/flake/systems.nix
#   "rodat@work" = home {
#     system = "x86_64-linux";
#     modules = [ { zscaler.enable = true; } ];
#   };
{
  config,
  inputs,
  withSystem,
  ...
}:
let
  home =
    {
      system,
      username ? "rodat",
      homeDirectory ? "/home/${username}",
      modules ? [ ],
    }:
    withSystem system (
      { pkgs, ... }:
      inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          config.flake.modules.homeManager.machine
          config.flake.modules.homeManager.standalone
          {
            home.username = username;
            home.homeDirectory = homeDirectory;
          }
        ]
        ++ modules;
      }
    );
in
{
  flake.homeConfigurations = {
    # Any other x86_64 Linux machine where the user is rodat.
    rodat = home { system = "x86_64-linux"; };
  };
}
