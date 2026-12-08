---
type: Learning
confirmed: 2026-12-04
kind: Gotcha
name: got-dotenvx-armor-tls
status: superseded
title: dotenvx Armor fails with ARMOR_UNREACHABLE behind Zscaler or the fnox proxy
ABOUT:
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Package/dotenvx]]"
  - "[[Tool/dotenvx]]"
  - "[[Tool/fnox]]"
TAGGED:
  - "[[Topic/networking]]"
  - "[[Topic/secrets]]"
  - "[[Topic/tls]]"
---

dotenvx 3.0 (Rust, ureq/rustls) trusts only Mozilla roots compiled into the binary: SSL_CERT_FILE, SSL_CERT_DIR and the system store are ignored, so any TLS-inspecting proxy breaks everything that talks to armor.dotenvx.com: login, Armor commands, and `dotenvx install`, which fetches install.sh from there. Confirmed with 3.0.0-rc2 on rodat, both direct (Zscaler) and through `fnox proxy run`. Local commands (run, get, set, encrypt, decrypt, keypair with .env.keys) make no network calls.

Workaround, tried once (2026-12-04): a local reverse proxy that trusts the system store, e.g. `mitmdump --mode reverse:https://armor.dotenvx.com@8977 --set ssl_verify_upstream_trusted_ca=/etc/ssl/certs/ca-certificates.crt`, plus DOTENVX_ARMOR_HOSTNAME=http://127.0.0.1:8977. The CLI accepts plain http there; `dotenvx login` got a device code and `install` got install.sh through it. Keep the proxy's flow logging off, since tokens pass through it. Not packaged.
