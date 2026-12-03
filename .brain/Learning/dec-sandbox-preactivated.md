---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-sandbox-preactivated
status: current
title: Sandbox images are pre-activated at build time
ABOUT:
  - "[[Host/sandbox]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/performance]]"
  - "[[Topic/sandbox]]"
---

hosts/sandbox/image.nix links home-files as Home Manager would instead of activating at start (start-up speed first). Neovim's language tools (~300 MB) are off there (programs.neovim.languageTools).
