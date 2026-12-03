---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-no-package-modules
status: current
title: Modules deliberately without a nix run package
ABOUT:
  - "[[Module/modules/flake/home-packages.nix]]"
RECORDED_IN:
  - "[[Document/home-packages-nix]]"
TAGGED:
  - "[[Topic/packaging]]"
---

git/gh (identity and login belong to each machine), direnv (shell hook), npm (one registry line + token), wit (nothing personal; upstream supports nix run), MCP servers (already in the claude package), shells/CLI tools, and machine-only modules (cachix, secrets, cns, rex) that need secrets, logins or services.
