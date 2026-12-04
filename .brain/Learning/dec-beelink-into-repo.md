---
type: Learning
confirmed: 2026-12-04
kind: Decision
name: dec-beelink-into-repo
status: current
title: The Beelink's whole NixOS config moves into this repo, with fnox instead of SOPS
ABOUT:
  - "[[Host/beelink]]"
  - "[[Tool/fnox]]"
  - "[[Tool/sops]]"
TAGGED:
  - "[[Topic/secrets]]"
---

The user decided on 2026-12-04 that this repo becomes the only source of the Beelink's system, desktop included, and its SOPS secrets move to fnox, like every other machine's (dec-sops-removed). sops-nix stays out of the flake. The SOPS files themselves aren't carried over; only the secret names are, set again with `fnox set NAME` on the machine.

thehumanworks/nixos (an older multiplatform config) has a #linux placeholder for the Beelink with hostName beelink, NetworkManager and systemd-boot, but no hardware, desktop or SOPS. It isn't what the machine runs.
