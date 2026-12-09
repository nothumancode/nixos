---
type: Learning
confirmed: 2026-12-09
kind: Gotcha
name: got-systemd-user-env
status: current
title: systemd user manager only reads session variables from PAM at start
ABOUT:
  - "[[Module/modules/home/cns.nix]]"
  - "[[Tool/zscaler]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/tls]]"
  - "[[Topic/wsl]]"
---

The systemd user manager takes environment.sessionVariables from PAM only when it starts, so variables added since are missing from user services until WSL restarts (seen: NODE_EXTRA_CA_CERTS missing there, CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE not). User services that need the Zscaler CA set it themselves, as cns.nix did until 2026-12-09.
