---
type: Profile
class: homeManager
name: homeManager.machine
path: modules/home/machine.nix
INCLUDES:
  - "[[Module/modules/home/cachix.nix]]"
  - "[[Module/modules/home/cns.nix]]"
  - "[[Module/modules/home/doppler.nix]]"
  - "[[Module/modules/home/mise.nix]]"
  - "[[Module/modules/home/rex.nix]]"
  - "[[Module/modules/home/secrets.nix]]"
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Profile/homeManager.core]]"
---

core plus what a personal machine has: secrets (fnox global config, age), cache-push, cns, Rex, Zscaler trust, gcloud. Reaches NixOS hosts and Macs through modules/user.nix (Home Manager as a NixOS or nix-darwin module); imports homeManager.core.
