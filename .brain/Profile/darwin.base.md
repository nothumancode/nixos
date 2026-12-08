---
type: Profile
class: darwin
name: darwin.base
path: modules/darwin.nix
status: current
INCLUDES:
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/darwin.nix]]"
  - "[[Profile/homeManager.machine]]"
---

Both Macs: the plain module modules/darwin.nix, the only module of each darwinSystem in flake.nix; it imports common.nix. The name is from the dendritic layout, gone since 2026-12-08.
