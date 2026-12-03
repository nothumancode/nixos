---
type: Secret
name: RADIUS_API_KEY
where: fnox (proxy rule /v1/**, /mcp, /mcp/**); platform env in sandboxes
STORED_IN:
  - "[[Tool/fnox]]"
---

Radius MCP server (sent as Authorization: Bearer); /login radius takes precedence
