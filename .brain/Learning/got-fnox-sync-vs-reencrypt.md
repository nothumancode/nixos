---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-fnox-sync-vs-reencrypt
status: superseded
title: "Adding an age recipient: sync vs reencrypt"
ABOUT:
  - "[[Command/fnox-reencrypt-age]]"
  - "[[Command/fnox-sync-age]]"
  - "[[Tool/age]]"
  - "[[Tool/fnox]]"
TAGGED:
  - "[[Topic/secrets]]"
---

With gcp-kms as source and age as sync target, `fnox sync -p age` (with KMS access) is enough; it rewrites the sync ciphertext for the current recipients. If age is the source provider, sync skips them: use `fnox reencrypt -p age` (--dry-run first), per profile.
