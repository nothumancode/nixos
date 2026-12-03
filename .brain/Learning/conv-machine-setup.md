---
type: Learning
confirmed: 2026-12-03
kind: Convention
name: conv-machine-setup
status: current
title: "machine-setup: diagnose with the doctor, then one step at a time"
ABOUT:
  - "[[Command/doctor]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/workflow]]"
---

Run doctor.sh; fix todo items top-down and rerun. Do non-human steps yourself (rebuild, cache-push, services); hand over browser logins, hidden-prompt secrets, Windows steps and sudo passwords with the exact command. Never print or ask for a secret in chat. Check `git status --short` before rebuilding; use sudo only if `sudo -n true` works.
