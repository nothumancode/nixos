---
type: Module
classes:
  - homeManager
name: modules/home/cachix.nix
status: removed 2026-12-09
CONFIGURES:
  - "[[Tool/cachix]]"
NEEDS_SECRET:
  - "[[Secret/CACHIX_AUTH_TOKEN]]"
---

cache-push: uploads the running system (or HM generation) to nixos-rodat.cachix.org, skipping what is there or on cache.nixos.org. Token CACHIX_AUTH_TOKEN from env or global fnox config.
