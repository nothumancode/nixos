---
type: Learning
confirmed: 2026-12-09
kind: Convention
name: conv-secrets-handling
status: current
title: Secrets live in Doppler; nothing in the config holds or needs one
ABOUT:
  - "[[Module/modules/home/doppler.nix]]"
  - "[[Tool/doppler]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/secrets]]"
---

`doppler login` once per machine and `doppler setup` per project directory; `doppler run -- <cmd>` passes a config's secrets to one command, and `dg NAME` prints one for a single command (TOKEN="$(dg TOKEN)" cmd). Tools sign in by themselves (/login in Claude Code and pi, gh auth login). Nothing in the config holds a secret, so rebuilding needs no credentials. fnox, the earlier tool, was removed on 2026-12-09 (dec-minimal-home).
