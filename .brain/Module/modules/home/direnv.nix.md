---
type: Module
classes:
  - homeManager
feature: direnv
name: modules/home/direnv.nix
status: committed
CONFIGURES:
  - "[[Tool/direnv]]"
---

direnv + nix-direnv (cached use flake, GC root); hides per-cd variable diff; .direnv/ globally gitignored.
