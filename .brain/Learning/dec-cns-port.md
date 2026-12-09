---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-cns-port
status: superseded
title: cns on NixOS-WSL listens on 47382
ABOUT:
  - "[[Host/rodat]]"
  - "[[Module/modules/home/cns.nix]]"
  - "[[Tool/wsl]]"
RECORDED_IN:
  - "[[Document/git-history]]"
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/networking]]"
  - "[[Topic/wsl]]"
---

WSL2 distros share one network stack and the Mise distro's cns daemon holds the default 47381; each daemon has its own identity, so only the port must differ (hosts/wsl services.cns.port).
