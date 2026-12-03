---
type: Learning
confirmed: 2026-12-03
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

Keys in ~/.pi/agent/auth.json beat env vars, so under fnox proxy pi sends its own saved key; `pi auth logout anthropic` to use the proxied one. Likewise /login radius takes precedence over RADIUS_API_KEY (sent as Authorization: Bearer).
