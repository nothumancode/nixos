---
type: Module
classes:
  - nixos
  - darwin
name: modules/binary-caches/default.nix
status: removed 2026-12-08; now in modules/caches.nix
CONFIGURES:
  - "[[Tool/cachix]]"
---

Applies modules/binary-caches/_caches.nix (the only list of caches; plain Nix read by CI and the doctor with nix eval -f). Sandbox image reads it as config.binaryCaches.
