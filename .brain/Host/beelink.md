---
type: Host
name: beelink
output: nixosConfigurations.beelink
path: hosts/beelink
platform: NixOS (desktop)
rebuild: nh os switch
status: defined, waiting for hosts/beelink/_hardware.nix; never switched
system: x86_64-linux
title: Beelink
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
USES_PROFILE:
  - "[[Profile/nixos.base]]"
---

A Beelink mini PC running NixOS with a desktop. Its user is tomas (UID 1000, /home/tomas), not rodat: the host sets user = "tomas". NH_FLAKE=/home/tomas/nixos#beelink. Its previous config (desktop, SOPS) lives only on the machine.
