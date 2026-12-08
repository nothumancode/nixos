---
type: Profile
class: nixos
name: nixos.base
path: modules/nixos.nix
status: current
INCLUDES:
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/nixos.nix]]"
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Profile/homeManager.machine]]"
---

Every NixOS host: the plain module modules/nixos.nix, which flake.nix puts first in each nixosSystem. It imports common.nix (Nix, caches, nh, fonts, Home Manager) and zscaler. The name is from the dendritic layout (flake.modules.nixos.base), gone since 2026-12-08.
