---
type: Learning
confirmed: 2026-12-06
kind: Gotcha
name: got-obscura-tls-roots
status: superseded
title: Obscura trusts only its own CA roots unless SSL_CERT_FILE names a bundle, so it fails behind Zscaler
ABOUT:
  - "[[Module/modules/home/agent-browser.nix]]"
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Tool/obscura]]"
TAGGED:
  - "[[Topic/tls]]"
---

obscura fetch https://example.com failed with CERTIFICATE_VERIFY_FAILED (stealth build) or a bare network error (rustls) on rodat behind Zscaler; with SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt both work. NixOS-WSL sets neither SSL_CERT_FILE nor NIX_SSL_CERT_FILE in shells. The agent-browser wrapper sets SSL_CERT_FILE to the system bundle when unset. agent-browser's --ca-cert is refused with Obscura.
