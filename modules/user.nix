# The user on NixOS hosts and Macs, with the Home Manager config for machines
# (homeManager.machine, modules/home/machine.nix) applied through Home
# Manager's NixOS and nix-darwin modules. Other Linux machines run Home Manager
# on its own (hosts/linux).
#
# The user is an option of each system, `user`, so a host with another user
# sets it (hosts/beelink: tomas). Features that act on the user (nh.nix,
# docker.nix) read config.user from the system too.
{
  config,
  inputs,
  lib,
  ...
}:
let
  userOption.options.user = lib.mkOption {
    type = lib.types.str;
    default = "rodat";
    description = "This machine's user, who gets homeManager.machine.";
  };

  homeManager = user: {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Move aside files Home Manager would replace instead of failing, e.g.
    # ~/.pi/agent/settings.json written by an agent run before the first switch.
    backupFileExtension = "hm-backup";
    users.${user}.imports = [ config.flake.modules.homeManager.machine ];
  };
in
{
  flake.modules.nixos.base =
    { config, ... }:
    {
      imports = [
        inputs.home-manager.nixosModules.home-manager
        userOption
      ];

      users.users.${config.user} = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
      };

      home-manager = homeManager config.user;
    };

  flake.modules.darwin.base =
    { config, ... }:
    {
      imports = [
        inputs.home-manager.darwinModules.home-manager
        userOption
      ];

      # The user whose defaults and Home Manager config this applies.
      system.primaryUser = config.user;
      users.users.${config.user}.home = "/Users/${config.user}";

      home-manager = homeManager config.user;
    };
}
