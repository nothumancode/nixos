---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-no-relate-mcp
status: current
title: "No MCP server on .brain: agents use one-shot relate calls"
ABOUT:
  - "[[Tool/pi]]"
  - "[[Tool/relate]]"
RECORDED_IN:
  - "[[Document/knowledge-skill]]"
TAGGED:
  - "[[Topic/agents]]"
---

Relate allows one writer per store, and `relate serve --mcp` holds it for the whole agent session: while pi's served .brain (2026-12-03), every other process got exit 5, even for reads without --read-only. Several agents work in this checkout at once, so .pi/mcp.json was removed; `brain` calls hold the store for milliseconds and retry while it is busy.
