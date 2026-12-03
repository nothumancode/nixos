---
type: Module
classes:
  - nixos
feature: docker
name: modules/docker.nix
status: committed
CONFIGURES:
  - "[[Tool/docker]]"
---

Docker Engine on NixOS hosts with buildx and compose; user in docker group (root-equivalent). Macs use Docker Desktop or OrbStack.
