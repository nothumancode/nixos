---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-npm-classic-token
status: current
title: The GHE npm registry only accepts a classic PAT with read:packages
ABOUT:
  - "[[Module/modules/home/npm.nix]]"
  - "[[Secret/GHE_NPM_TOKEN]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/secrets]]"
---

gh's token doesn't work. Create it at leadforensics.ghe.com settings/tokens (classic), store with fnox set GHE_NPM_TOKEN.
