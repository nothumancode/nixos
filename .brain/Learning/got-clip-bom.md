---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-clip-bom
status: current
title: clip.exe keeps the UTF-16 BOM as text
ABOUT:
  - "[[Tool/neovim]]"
RECORDED_IN:
  - "[[Document/git-history]]"
TAGGED:
  - "[[Topic/editor]]"
  - "[[Topic/wsl]]"
---

Neovim's <leader>y sends ASCII through clip.exe and anything else through PowerShell Set-Clipboard (exact, ~0.5 s). Linewise yanks no longer add an extra newline.
