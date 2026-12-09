---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-no-package-modules
status: superseded
title: Which programs get a nix run package
ABOUT:
  - "[[Module/packages.nix]]"
TAGGED:
  - "[[Topic/packaging]]"
---

Only the agents (claude, codex, pi) and the pkgs/ programs (fnox, relate), in packages.nix. Not git/gh (identity and login belong to each machine), direnv (shell hook), npm (one registry line and a token), wit (upstream supports nix run), Neovim (its package was removed on 2026-12-08, used once), shells and CLI tools, or what needs secrets, logins or services (cachix, cns, rex).
