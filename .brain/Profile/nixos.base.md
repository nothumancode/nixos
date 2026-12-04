---
type: Profile
class: nixos
name: nixos.base
path: modules/base.nix
INCLUDES:
  - "[[Module/modules/1password.nix]]"
  - "[[Module/modules/binary-caches/default.nix]]"
  - "[[Module/modules/docker.nix]]"
  - "[[Module/modules/fonts.nix]]"
  - "[[Module/modules/nh.nix]]"
  - "[[Module/modules/nix.nix]]"
  - "[[Module/modules/user.nix]]"
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Profile/homeManager.machine]]"
---

Profile every NixOS host starts from; features add to it (user, nix, binary caches, nh, fonts, Docker, Zscaler).
