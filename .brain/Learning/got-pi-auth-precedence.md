---
type: Learning
confirmed: 2026-12-09
kind: Gotcha
name: got-pi-auth-precedence
status: current
title: pi prefers its saved logins over environment keys
ABOUT:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Secret/RADIUS_API_KEY]]"
  - "[[Tool/pi]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/secrets]]"
---

Keys in ~/.pi/agent/auth.json beat env vars, so pi sends its own saved key even when ANTHROPIC_API_KEY is set (seen with fnox's proxy, removed 2026-12-09); `pi auth logout anthropic` to use the environment's. Likewise /login radius took precedence over RADIUS_API_KEY.
