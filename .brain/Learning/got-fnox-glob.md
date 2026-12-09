---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-fnox-glob
status: superseded
title: fnox proxy path `*` matches one segment only
ABOUT:
  - "[[Secret/OPENROUTER_API_KEY]]"
  - "[[Secret/RADIUS_API_KEY]]"
  - "[[Tool/fnox]]"
TAGGED:
  - "[[Topic/secrets]]"
---

/v1/* allows /v1/models but refuses /v1/messages/count_tokens; use **. Rules: Radius /v1/**, /mcp, /mcp/**; OpenRouter /api/**.
