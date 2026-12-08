---
type: Session
agent: claude-code
date: 2026-12-08
name: 2026-12-08-claude-pi-open-tui-diff
request: |-
  pi failed to start: pi-open-tui's extension could not find module 'diff'. Bundle what is missing, rebuild, commit and push.
started: 2026-12-08T00:00
WORKED_ON:
  - "[[Module/modules/home/pi.nix]]"
---

pi-open-tui 0.4.10 has a runtime dependency, diff (jsdiff 9.0.0), which pi does not provide. pi.nix's pinned packages gained a dependencies list, pinned by hash and unpacked into the package's node_modules; the extraPackages attempt (a program on PATH, not a Node module) was dropped. Rebuilt, the TUI starts with open-tui loaded; the reason is in config-notes under pi.nix.
