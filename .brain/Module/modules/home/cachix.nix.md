---
type: Module
classes:
  - homeManager
feature: cachix
name: modules/home/cachix.nix
status: committed
CONFIGURES:
  - "[[Tool/cachix]]"
NEEDS_SECRET:
  - "[[Secret/CACHIX_AUTH_TOKEN]]"
---

cache-push: uploads the running system (or HM generation) to nixos-rodat.cachix.org, skipping what is there or on cache.nixos.org. Token CACHIX_AUTH_TOKEN from env or global fnox config.
