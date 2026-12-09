---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-sops-removed
status: superseded
title: sops/sops-nix removed; fnox (GCP KMS + age) is the only secrets tool
ABOUT:
  - "[[Tool/age]]"
  - "[[Tool/fnox]]"
  - "[[Tool/sops]]"
SUPERSEDES:
  - "[[Learning/dec-sops-era]]"
TAGGED:
  - "[[Topic/secrets]]"
---

Removed 2026-12-03 with .sops.yaml and secrets/env.yaml. The "sops" names in fnox.toml only name the existing GCP KMS keyring/key that fnox still uses.
