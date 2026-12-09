---
type: Learning
confirmed: 2026-12-09
kind: Gotcha
name: got-secret-stray-quote
status: current
title: "A 401 from a provider: check the stored value first"
ABOUT:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Secret/OPENROUTER_API_KEY]]"
  - "[[Secret/RADIUS_API_KEY]]"
  - "[[Tool/fnox]]"
TAGGED:
  - "[[Topic/secrets]]"
---

ANTHROPIC_API_KEY and OPENROUTER_API_KEY once had a stray trailing quote, and the Radius key a "Bearer " prefix, which gave 401 with or without the proxy. Re-store it where it lives (fnox then, Doppler since 2026-12-09).
