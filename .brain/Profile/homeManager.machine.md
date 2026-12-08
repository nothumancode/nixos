---
type: Profile
class: homeManager
name: homeManager.machine
path: modules/home/machine.nix
status: current
INCLUDES:
  - "[[Module/modules/home/cachix.nix]]"
  - "[[Module/modules/home/cns.nix]]"
  - "[[Module/modules/home/doppler.nix]]"
  - "[[Module/modules/home/machine.nix]]"
  - "[[Module/modules/home/mise.nix]]"
  - "[[Module/modules/home/rex.nix]]"
  - "[[Profile/homeManager.core]]"
---

Every machine's user, modules/home/machine.nix: core plus cache-push, cns, Doppler, mise, Rex, age, gcloud and the global fnox config. modules/common.nix gives it to the user on NixOS and the Macs.
