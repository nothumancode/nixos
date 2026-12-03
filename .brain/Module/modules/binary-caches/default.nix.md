---
type: Module
classes:
  - nixos
  - darwin
feature: binary-caches
name: modules/binary-caches/default.nix
status: committed
CONFIGURES:
  - "[[Tool/cachix]]"
---

Applies modules/binary-caches/_caches.nix (the only list of caches; plain Nix read by CI and the doctor with nix eval -f). Sandbox image reads it as config.binaryCaches.
