---
type: Learning
confirmed: 2026-12-08
kind: Gotcha
name: got-bun-node-certs
status: current
title: Tools that bundle their CA roots fail behind Zscaler until a variable points them at the system bundle
ABOUT:
  - "[[Module/modules/zscaler/default.nix]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
  - "[[Tool/uv]]"
TAGGED:
  - "[[Topic/tls]]"
---

modules/zscaler sets, for every session: SSL_CERT_FILE (httpx, so the OpenAI and Anthropic Python SDKs; also OpenSSL, Go, rustls-native-certs), REQUESTS_CA_BUNDLE (requests from PyPI uses certifi and ignores SSL_CERT_FILE; botocore reads it too), NODE_EXTRA_CA_CERTS (Node and Bun binaries not from nixpkgs: Claude Code, pi), UV_SYSTEM_CERTS and CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE (gcloud). Tested on rodat 2026-12-08, each with and without its variable: requests and httpx failed until theirs were added that day; nixpkgs' node, bun, deno and uv 0.13 work with none, as do curl, wget, git, gh, npm, pip, urllib and grpcio. Setting SSL_CERT_FILE broke none of them, nor nix, and dev shells keep it. NIX_SSL_CERTS is not a real variable (NIX_SSL_CERT_FILE is). User services don't get new session variables until the user manager restarts (got-systemd-user-env).
