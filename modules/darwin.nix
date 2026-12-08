{ config, inputs, ... }:
let
  inherit (config.host) user;
in
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ./common.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = user;
  users.users.${user}.home = "/Users/${user}";

  home-manager.users.${user}.home.shellAliases.rebuild = "nh darwin switch";

  programs.zsh.enable = true;

  system.stateVersion = 6;
}
