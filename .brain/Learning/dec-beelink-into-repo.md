---
type: Learning
confirmed: 2026-12-09
kind: Decision
name: dec-beelink-into-repo
status: current
title: The Beelink's whole NixOS config moves into this repo; its SOPS secrets move out of Nix
ABOUT:
  - "[[Host/beelink]]"
  - "[[Tool/doppler]]"
  - "[[Tool/sops]]"
TAGGED:
  - "[[Topic/secrets]]"
---

The user decided on 2026-12-04 that this repo becomes the only source of the Beelink's system, desktop included, and that its SOPS secrets move out of Nix, like every other machine's: to fnox then, to Doppler since 2026-12-09 (dec-minimal-home). sops-nix stays out of the flake. The SOPS files themselves aren't carried over; only the secret names are, set again in Doppler.

thehumanworks/nixos (an older multiplatform config) has a #linux placeholder for the Beelink with hostName beelink, NetworkManager and systemd-boot, but no hardware, desktop or SOPS. It isn't what the machine runs.
