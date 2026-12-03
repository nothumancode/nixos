---
type: Learning
confirmed: 2026-12-03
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
