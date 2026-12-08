{ config, pkgs, ... }:
let
  checkout = "${config.home.homeDirectory}/nixos";
in
{
  imports = [
    ./core.nix
    ./cachix.nix
    ./cns.nix
    ./doppler.nix
    ./mise.nix
    ./rex.nix
  ];

  home.packages = [
    pkgs.age
    pkgs.google-cloud-sdk
  ];

  xdg.configFile."fnox/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${checkout}/fnox.toml";
}
