---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-secrets-handling
status: current
title: "Secrets: fnox set at a hidden prompt; pass non-exported secrets to one command"
ABOUT:
  - "[[Command/fnox-get-scoped]]"
  - "[[Command/fnox-set]]"
  - "[[Tool/fnox]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/secrets]]"
---

`fnox set NAME` in ~/nixos keeps values out of shell history. For a secret fnox doesn't export, scope it: GHE_NPM_TOKEN="$(fnox get GHE_NPM_TOKEN)" npm install. Keep plaintext out of fnox.toml (encrypted values or provider refs only). No credentials are needed to rebuild.
