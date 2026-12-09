---
type: Learning
confirmed: 2026-12-07
kind: Decision
name: dec-rex-windows-cli
status: superseded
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

Only the NixOS-WSL host uses the Windows Rex app's CLI. It must address Windows panes, while the separate native Linux Rex server must stay available to the cns forward. The Windows rex.exe accepts CLI commands from WSL; whoami reports a named pipe rather than the distro's Unix socket.
