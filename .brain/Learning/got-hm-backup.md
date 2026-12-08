---
type: Learning
confirmed: 2026-12-08
kind: Gotcha
name: got-hm-backup
status: current
title: Pre-existing files Home Manager manages are moved to *.hm-backup
ABOUT:
  - "[[Module/modules/common.nix]]"
  - "[[Tool/home-manager]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/workflow]]"
---

home-manager.backupFileExtension = "hm-backup" (modules/common.nix). If that backup already exists, activation fails: move it aside and retry (journalctl -u home-manager-$USER).
