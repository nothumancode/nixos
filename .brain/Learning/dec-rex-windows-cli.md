---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-rex-windows-cli
status: current
title: Rex routes to the Windows CLI only on WSL
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/home/rex.nix]]"
  - "[[Tool/rex]]"
RECORDED_IN:
  - "[[Document/git-history]]"
TAGGED:
  - "[[Topic/terminal]]"
  - "[[Topic/wsl]]"
---

programs.rex.windowsCli is null by default and set only in hosts/wsl; Linux and macOS get native Rex. Completions are generated either way.
