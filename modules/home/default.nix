# Home Manager config for rodat's machines: the portable ./core.nix, plus what
# a personal machine has on top: secrets, pushing to the binary cache, cns, Rex,
# Zscaler trust and gcloud. NixOS and macOS hosts load it through modules/nixos
# and modules/darwin; other Linux machines through homeConfigurations in
# flake.nix, together with ./standalone.nix. The username and home directory
# come from those entry points.
{ pkgs, ... }:
{
  imports = [
    ./core.nix
    ./cachix.nix
    ./cns.nix
    ./rex.nix
    ./secrets.nix
    ../zscaler/home.nix
  ];

  # sops decrypts the secrets with gcloud's Application Default Credentials.
  home.packages = [ pkgs.google-cloud-sdk ];
}
