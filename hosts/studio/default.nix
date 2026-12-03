# Mac Studio (darwinConfigurations.studio). Only what is specific to this machine
# lives here; the rest comes from darwin.base (modules/base.nix).
{ config, inputs, ... }:
{
  flake.darwinConfigurations.studio = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      {
        imports = [ config.flake.modules.darwin.base ];

        nixpkgs.hostPlatform = "aarch64-darwin";

        # nh would otherwise build the configuration named after the hostname.
        programs.nh.flake = "/Users/rodat/nixos#studio";
      }
    ];
  };
}
