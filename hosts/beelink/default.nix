# The Beelink (nixosConfigurations.beelink), a NixOS desktop whose user is
# tomas, not rodat. Only what is specific to this machine lives here; the rest
# comes from nixos.base (modules/base.nix), Home Manager's homeManager.machine
# included.
#
# _hardware.nix is the machine's /etc/nixos/hardware-configuration.nix. Until
# it is committed this configuration doesn't exist, so the flake and CI don't
# fail for want of it; then remove the pathExists guard.
{
  config,
  inputs,
  lib,
  ...
}:
{
  flake.nixosConfigurations = lib.optionalAttrs (builtins.pathExists ./_hardware.nix) {
    beelink = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        {
          imports = [
            ./_hardware.nix
            config.flake.modules.nixos.base
          ];

          nixpkgs.hostPlatform = "x86_64-linux";

          # UID 1000 and /home/tomas already exist; NixOS keeps both.
          user = "tomas";

          # The configuration isn't named after the hostname, so nh needs its
          # name.
          programs.nh.flake = "/home/tomas/nixos#beelink";

          # From the machine's previous configuration, still to carry over: boot
          # loader, hostname, networking, desktop, locale and time zone, tomas's
          # other groups, and system.stateVersion (the NixOS release first
          # installed there; never change it).
        }
      ];
    };
  };
}
