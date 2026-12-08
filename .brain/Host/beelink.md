---
type: Host
name: beelink
output: nixosConfigurations.beelink
path: hosts/beelink
platform: NixOS (desktop)
rebuild: nh os switch
status: hardware file and host settings ported 2026-12-05; never switched
system: x86_64-linux
title: Beelink
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
USES_PROFILE:
  - "[[Profile/nixos.base]]"
---

A Beelink mini PC running NixOS with a desktop. Its user is tomas (UID 1000, /home/tomas), not rodat: flake.nix passes user = "tomas". rodat keeps a plain second account there (UID 1001, no Home Manager, no sudo), as in the previous config. tomas's Rex server runs there, with rex-http bridging it to the home LAN on port 7297. NH_FLAKE=/home/tomas/nixos#beelink. Its previous config (desktop, SOPS) lives only on the machine.
