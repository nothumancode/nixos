---
type: Learning
confirmed: 2026-12-08
kind: Open
name: open-agent-telemetry-logfire
status: open
title: Claude Code and pi telemetry not yet seen arriving in Logfire
ABOUT:
  - "[[Module/modules/home/agent-telemetry]]"
  - "[[Secret/LOGFIRE_TOKEN]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/secrets]]"
---

Checked on 2026-12-08: the write token authenticates against logfire-eu (an empty export gets 422, a wrong token 401), Logfire decodes OTLP JSON (what pi-opentelemetry's http exporters send), pi loads the built extension and exported a metric to a local capture server with the Authorization header, and Claude's otelHeadersHelper returns the header without LOGFIRE_TOKEN in the environment. Not yet seen: data from a real Claude Code or pi session in the Logfire UI (services claude-code and pi-coding-agent). Check there, fix what is missing, then delete this item.
