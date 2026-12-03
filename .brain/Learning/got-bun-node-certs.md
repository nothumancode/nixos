---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-bun-node-certs
status: current
title: Bun/Node tools (pi, Claude Code) ignore the system CA store
ABOUT:
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
  - "[[Tool/uv]]"
TAGGED:
  - "[[Topic/tls]]"
---

They need NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt behind Zscaler; uv needs UV_SYSTEM_CERTS=1. Both are set system-wide by modules/zscaler. NIX_SSL_CERTS is not a real variable (NIX_SSL_CERT_FILE is).
