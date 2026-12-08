---
type: Host
hostname: nixos
name: rodat
output: nixosConfigurations.rodat
path: hosts/wsl.nix
platform: NixOS-WSL
rebuild: nh os switch
status: active daily machine
system: x86_64-linux
title: NixOS-WSL
PULLS_FROM:
  - "[[Cache/cache.nixos.org]]"
  - "[[Cache/cache.numtide.com]]"
  - "[[Cache/nixos-rodat.cachix.org]]"
RUNS_ON:
  - "[[Tool/nixos-wsl]]"
  - "[[Tool/wsl]]"
USES_PROFILE:
  - "[[Profile/nixos.base]]"
---

The WSL machine on Windows. Hostname is 'nixos' but the config is 'rodat' (NH_FLAKE=/home/rodat/nixos#rodat). 16 threads, 11 GiB RAM VM, behind Zscaler (zscaler.enable = true). Nix limited to max-jobs 4 x cores 4. cns on port 47382. rex routes to the Windows Rex CLI.
