---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-gh-tokens-outside-nix
status: current
title: gh tokens stay out of Nix
ABOUT:
  - "[[Module/modules/home/gh.nix]]"
  - "[[Tool/gh]]"
TAGGED:
  - "[[Topic/git]]"
  - "[[Topic/secrets]]"
---

The store is world-readable. Tokens live in ~/.config/gh/hosts.yml (plain text, user-only: WSL has no keyring); rebuilds don't touch it; a wiped distro just needs gh auth login per host.
