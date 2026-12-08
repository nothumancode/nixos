---
type: Module
classes:
  - nixos
  - homeManager
name: modules/zscaler/default.nix
status: committed
CONFIGURES:
  - "[[Tool/uv]]"
  - "[[Tool/zscaler]]"
---

Opt-in zscaler.enable: trust the Zscaler root CA system-wide incl. nix-daemon fetchers (NIX_SSL_CERT_FILE), NODE_EXTRA_CA_CERTS, UV_SYSTEM_CERTS, gcloud CA. zscaler.caBundle for Fedora/RHEL.
