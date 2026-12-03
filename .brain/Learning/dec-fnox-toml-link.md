---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-fnox-toml-link
status: current
title: fnox.toml in the repo, linked to ~/.config/fnox/config.toml
ABOUT:
  - "[[Module/modules/home/secrets.nix]]"
  - "[[Tool/fnox]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/secrets]]"
---

Home Manager manages only the link (to the writable checkout, not the store copy) and shell integration, not the TOML contents, so editing needs no rebuild.
