---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-uv-scripts
status: superseded
title: PEP 723 uv scripts in Neovim
ABOUT:
  - "[[Command/uv-script-sync]]"
  - "[[Tool/basedpyright]]"
  - "[[Tool/uv]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/editor]]"
---

For a .py with a # /// script block, Neovim asks uv for that script's interpreter; opening never installs or runs anything. After saving new deps, :UvScriptSync (Space c s) runs uv sync --script and refreshes basedpyright. Other files keep their project environment.
