---
type: Learning
confirmed: 2026-12-09
kind: Gotcha
name: got-npm-classic-token
status: current
title: The GHE npm registry only accepts a classic PAT with read:packages
ABOUT:
  - "[[Secret/GHE_NPM_TOKEN]]"
  - "[[Tool/doppler]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/secrets]]"
---

gh's token doesn't work. Create it at leadforensics.ghe.com settings/tokens (classic), keep it in Doppler and pass it only to npm: GHE_NPM_TOKEN="$(doppler secrets get GHE_NPM_TOKEN --plain)" npm install. The config no longer sets up the registry (npm.nix removed 2026-12-09); a project that needs it does, in its own .npmrc.
