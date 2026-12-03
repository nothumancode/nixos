---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-rex-wsl
status: current
title: "Rex runs on Windows: fonts and setup belong there"
ABOUT:
  - "[[Module/modules/fonts.nix]]"
  - "[[Module/modules/home/rex.nix]]"
  - "[[Tool/rex]]"
RECORDED_IN:
  - "[[Document/claude-memory]]"
TAGGED:
  - "[[Topic/terminal]]"
  - "[[Topic/wsl]]"
---

Don't run `rex skill setup` from WSL (it writes the Windows-side ~/.claude, and settings.json here is a read-only HM link); rex.nix installs the skill and SessionStart hook. The rex wrapper hard-codes the Windows rex.com path and breaks if Rex moves. Fonts in NixOS only reach WSLg apps; Rex has a built-in Nerd Font symbol fallback. REX_BLOCK reaches WSL via WSLENV.
