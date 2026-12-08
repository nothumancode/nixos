{ config, pkgs, ... }:
let
  checkout = "${config.home.homeDirectory}/nixos";
  gcloudProject = "default-rodat";
in
{
  imports = [
    ./core.nix
    ./agent-telemetry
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

  home.sessionVariables = {
    CLOUDSDK_CORE_PROJECT = gcloudProject;
    GOOGLE_CLOUD_PROJECT = gcloudProject;
    GOOGLE_CLOUD_QUOTA_PROJECT = gcloudProject;
  };

  xdg.configFile."fnox/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${checkout}/fnox.toml";
}
