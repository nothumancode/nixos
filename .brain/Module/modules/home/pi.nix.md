---
type: Module
classes:
  - homeManager
feature: pi
name: modules/home/pi.nix
run: nix run .#pi
status: committed
CONFIGURES:
  - "[[Tool/pi]]"
  - "[[Tool/radius]]"
NEEDS_SECRET:
  - "[[Secret/ANTHROPIC_API_KEY]]"
  - "[[Secret/OPENAI_API_KEY]]"
  - "[[Secret/OPENROUTER_API_KEY]]"
  - "[[Secret/RADIUS_API_KEY]]"
---

pi with settings, models (OpenRouter overrides with contextWindow), npm packages pinned by hash, and the radius MCP server. Package keeps state in ~/.local/state/nix-run/pi.
