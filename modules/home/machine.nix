# Home Manager config for rodat's machines (homeManager.machine): the portable
# homeManager.core (./core.nix), plus what a personal machine has on top:
# secrets, pushing to the binary cache, cns, Rex, Zscaler trust and gcloud.
# NixOS and macOS hosts load it through modules/user.nix; other Linux machines
# through hosts/linux, together with homeManager.standalone. The username and
# home directory come from those entry points.
{ config, ... }:
{
  flake.modules.homeManager.machine =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.homeManager; [
        core
        cachix
        cns
        doppler
        mise # native installer runs on activation; not in pre-activated sandboxes
        rex
        secrets
        zscaler
      ];

      # fnox's GCP KMS provider uses gcloud's Application Default Credentials.
      home.packages = [ pkgs.google-cloud-sdk ];
    };
}
