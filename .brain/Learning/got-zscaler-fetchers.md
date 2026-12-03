---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-zscaler-fetchers
status: current
title: "Fixed-output fetchers behind Zscaler: NIX_GIT_SSL_CAINFO does nothing"
ABOUT:
  - "[[Command/nix-daemon-env]]"
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Tool/zscaler]]"
RECORDED_IN:
  - "[[Document/claude-memory-etc]]"
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/tls]]"
---

nix-prefetch-git doesn't export GIT_SSL_CAINFO, and nix.settings.ssl-cert-file alone only covers Nix's own downloads. The working fix (modules/zscaler) sets NIX_SSL_CERT_FILE on nix-daemon; Nix mounts the cert file into FOD sandboxes. If fetchers fail TLS again, check `systemctl show nix-daemon -p Environment`.
