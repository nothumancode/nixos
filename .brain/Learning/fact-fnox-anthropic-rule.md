---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-fnox-anthropic-rule
status: superseded
title: fnox proxy rule for ANTHROPIC_API_KEY
ABOUT:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/fnox]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/secrets]]"
---

Only api.anthropic.com under /v1/** and /api/** (Claude Code sends the key to its own /api endpoints too), GET/POST/DELETE, header x-api-key. A fixed placeholder (fnox-proxy-placeholder-anthropic-api-key) means Claude Code asks "use this API key?" once, since it remembers by the key's last 20 characters.
