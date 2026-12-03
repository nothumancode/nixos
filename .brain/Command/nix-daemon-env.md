---
type: Command
command: systemctl show nix-daemon -p Environment
name: nix-daemon-env
FOR:
  - "[[Tool/nix]]"
  - "[[Tool/zscaler]]"
---

Check NIX_SSL_CERT_FILE is on the daemon when fetchers fail TLS behind Zscaler.
