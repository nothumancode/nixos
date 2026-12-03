# The user on NixOS hosts and Macs, with the Home Manager config for machines
# (homeManager.machine, modules/home/machine.nix) applied through Home
# Manager's NixOS and nix-darwin modules. Other Linux machines run Home Manager
# on its own (hosts/linux).
{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config) user;

  homeManager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Move aside files Home Manager would replace instead of failing, e.g.
    # ~/.pi/agent/settings.json written by an agent run before the first switch.
    backupFileExtension = "hm-backup";
    users.${user}.imports = [ config.flake.modules.homeManager.machine ];
  };
in
{
  options.user = lib.mkOption {
    type = lib.types.str;
    default = "rodat";
    description = "The user on NixOS hosts and Macs.";
  };

  config.flake.modules.nixos.base = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    users.users.${user} = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };

    home-manager = homeManager;
  };

  config.flake.modules.darwin.base = {
    imports = [ inputs.home-manager.darwinModules.home-manager ];

    # The user whose defaults and Home Manager config this applies.
    system.primaryUser = user;
    users.users.${user}.home = "/Users/${user}";

    home-manager = homeManager;
  };
}
