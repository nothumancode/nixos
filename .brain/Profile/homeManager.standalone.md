---
type: Profile
class: homeManager
name: homeManager.standalone
path: modules/home/standalone.nix
INCLUDES:
  - "[[Module/modules/1password.nix]]"
  - "[[Module/modules/fonts.nix]]"
  - "[[Module/modules/nh.nix]]"
  - "[[Module/modules/nix.nix]]"
---

Only for Linux without NixOS: targets.genericLinux, user nix.conf, nh and rebuild, fonts.
