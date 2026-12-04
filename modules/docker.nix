# Docker Engine on NixOS hosts, as a systemd service, with the docker CLI and
# its buildx and compose plugins. The docker group lets the user use it without
# sudo, which is root-equivalent. dockerd trusts the system CA bundle, so with
# zscaler.enable image pulls work behind Zscaler; builds that download inside
# a container still need the root in the image.
{
  flake.modules.nixos.base =
    { config, ... }:
    {
      virtualisation.docker.enable = true;
      users.users.${config.user}.extraGroups = [ "docker" ];
    };
}
