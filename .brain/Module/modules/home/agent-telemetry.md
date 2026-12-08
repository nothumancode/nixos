---
type: Module
classes:
  - homeManager
name: modules/home/agent-telemetry
status: uncommitted
CONFIGURES:
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
NEEDS_SECRET:
  - "[[Secret/LOGFIRE_TOKEN]]"
---

Claude Code and pi OpenTelemetry export to Logfire EU, machines only: Claude settings env + otelHeadersHelper, pi-opentelemetry built with its npm deps, and a pi launcher that sets the OTEL env. Reasons in config-notes.
