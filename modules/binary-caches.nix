# Binary caches every machine pulls from besides cache.nixos.org, as
# URL = public key. This file is the only list: modules/nixos adds them to
# NixOS hosts, and on other distros the machine-setup skill's doctor checks
# /etc/nix/nix.conf against it and prints the lines to add.
#
# Don't run `cachix use`: on NixOS it writes to /etc/nixos, which this flake
# doesn't read, and elsewhere it edits nix.conf behind the config's back.
{
  # Prebuilt Claude Code and pi (the llm-agents input).
  "https://cache.numtide.com" = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";

  # Ours: everything `cache-push` uploads from these machines
  # (modules/home/cachix.nix).
  "https://nixos-rodat.cachix.org" =
    "nixos-rodat.cachix.org-1:qiiirTlQhDDm3H23LJbBtH12UTGMG1S31N7Xt91sfuU=";
}
