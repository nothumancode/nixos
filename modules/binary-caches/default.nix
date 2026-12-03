# The binary caches in ./_caches.nix, the only list: NixOS hosts and Macs get
# them here, and the sandbox image reads them as config.binaryCaches
# (hosts/sandbox/image.nix). On other distros the daemon ignores substituters
# from users it doesn't trust, so they go in /etc/nix/nix.conf instead
# (machine-setup skill, binary-caches).
#
# Don't run `cachix use`: on NixOS it writes to /etc/nixos, which this flake
# doesn't read, and elsewhere it edits nix.conf behind the config's back.
{ config, lib, ... }:
let
  caches = config.binaryCaches;
  settings = {
    nix.settings = {
      extra-substituters = lib.attrNames caches;
      extra-trusted-public-keys = lib.attrValues caches;
    };
  };
in
{
  options.binaryCaches = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = import ./_caches.nix;
    readOnly = true;
    description = "Binary caches besides cache.nixos.org, as URL = public key.";
  };

  config.flake.modules = {
    nixos.base = settings;
    darwin.base = settings;
  };
}
