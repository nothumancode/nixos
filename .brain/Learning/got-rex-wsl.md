---
type: Learning
confirmed: 2026-12-07
kind: Gotcha
name: got-rex-wsl
status: superseded
title: "Rex runs on Windows: fonts and setup belong there"
ABOUT:
  - "[[Module/modules/common.nix]]"
  - "[[Module/modules/home/rex.nix]]"
  - "[[Tool/rex]]"
RECORDED_IN:
  - "[[Document/claude-memory]]"
TAGGED:
  - "[[Topic/terminal]]"
  - "[[Topic/wsl]]"
---

Don't run `rex skill setup` from WSL (it writes the Windows-side ~/.claude, and settings.json here is a read-only HM link); rex.nix installs the skill and SessionStart hook. The rex wrapper hard-codes the Windows rex.exe path and breaks if Rex moves. Fonts in NixOS only reach WSLg apps; Rex has a built-in Nerd Font symbol fallback. REX_BLOCK reaches WSL via WSLENV.

When rex-web reports a Windows drive path for its Linux executable, check `rex whoami --json`: the WSL wrapper can return the correct block ID from an npipe: endpoint. rex-web must treat that as a Windows-owned pane and start its Linux child through wsl.exe. As of 2026-12-07 the fix is local in ~/projects/rex-plugins, not in a published release; replacing ~/.local/bin/rex-web with a release can lose it.
