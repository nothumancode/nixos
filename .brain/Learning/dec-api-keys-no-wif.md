---
type: Learning
confirmed: 2026-12-09
kind: Decision
name: dec-api-keys-no-wif
status: current
title: Agents sign in or use API keys; Anthropic WIF removed on purpose
ABOUT:
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/secrets]]"
---

On machines the user signs in to each tool; nothing injects keys (dec-minimal-home). Sandboxes get keys from the platform's secrets. claude-wif.nix (GCP Workload Identity Federation for Claude) was removed; don't bring it back.
