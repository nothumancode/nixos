---
type: Module
classes:
  - homeManager
name: modules/home/direnv.nix
status: removed 2026-12-08; now in modules/home/core.nix
CONFIGURES:
  - "[[Tool/direnv]]"
---

direnv + nix-direnv (cached use flake, GC root); hides per-cd variable diff; .direnv/ globally gitignored.
