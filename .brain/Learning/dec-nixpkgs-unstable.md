---
type: Learning
confirmed: 2026-12-05
kind: Decision
name: dec-nixpkgs-unstable
status: current
title: nixpkgs stays on nixos-unstable; lagging tools use release binaries in pkgs/
ABOUT:
  - "[[Package/fnox]]"
RECORDED_IN:
  - "[[Document/git-history]]"
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/packaging]]"
---

Changing branch wouldn't help: every branch had fnox 1.42.1 when 1.51.0 was out. Building fnox from its flake compiled hundreds of crates for 10+ minutes.

Reconfirmed 2026-12-05 when NixOS 26.11 came out: the user chose to stay on nixos-unstable rather than move nixpkgs, home-manager and nix-darwin to the 26.11 branches. Unstable was already 27.05 (locked 2026-12-01) and included 26.11's changes, with no deprecation warnings. Don't raise stateVersion on a release: it records the first-installed release (26.05) and gates stateful defaults.
