{ config, inputs, ... }:
let
  inherit (config.host) user;
in
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  nixpkgs.hostPlatform = "x86_64-linux";

  wsl.enable = true;
  wsl.defaultUser = user;

  zscaler.enable = true;

  nix.settings = {
    max-jobs = 4;
    cores = 4;
  };

  system.stateVersion = "26.05";
}
