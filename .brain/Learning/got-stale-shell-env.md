---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-stale-shell-env
status: current
title: A shell started before a switch keeps the old environment
ABOUT:
  - "[[Command/rebuild]]"
  - "[[Host/rodat]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/workflow]]"
  - "[[Topic/wsl]]"
---

__NIXOS_SET_ENVIRONMENT_DONE=1 (and __HM_SESS_VARS_SOURCED for Home Manager vars) make startup scripts skip re-loading. Where NH_FLAKE is empty, `rebuild` fails with "nixos-config was not found": run `nh os switch ~/nixos#rodat`. A new terminal, or wsl --shutdown, clears it.
