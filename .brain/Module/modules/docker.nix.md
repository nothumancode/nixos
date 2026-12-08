---
type: Module
classes:
  - nixos
name: modules/docker.nix
status: removed 2026-12-08; now in modules/nixos.nix
CONFIGURES:
  - "[[Tool/docker]]"
---

Docker Engine on NixOS hosts with buildx and compose; user in docker group (root-equivalent). Macs use Docker Desktop or OrbStack.
