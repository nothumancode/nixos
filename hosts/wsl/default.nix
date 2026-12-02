# NixOS-WSL (nixosConfigurations.rodat). Only what is specific to this machine
# lives here; the rest comes from modules/nixos.
#
# NixOS-WSL options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL
{ inputs, ... }:
{
  imports = [
    inputs.nixos-wsl.nixosModules.default
    ../../modules/nixos
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  wsl.enable = true;
  wsl.defaultUser = "rodat";

  # The work network intercepts TLS with Zscaler.
  zscaler.enable = true;

  # The hostname is "nixos", so nh needs the configuration name.
  programs.nh.flake = "/home/rodat/nixos#rodat";

  # rex runs the Windows CLI to reach the Rex server on Windows.
  home-manager.users.rodat.programs.rex.windowsCli =
    "/mnt/c/Users/RodaT/AppData/Local/Superlogical/Rex/rex.com";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
