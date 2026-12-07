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

pi with settings, models (OpenRouter overrides with contextWindow), npm packages pinned by hash, user-wide skills from nothumancode/agents, and the radius MCP server. Package keeps state in ~/.local/state/nix-run/pi.

Use literal directories in settings.skills: on pi 1.8.0, adding <repo>/plugins/*/skills beside <repo>/skills left neither set visible in RPC get_commands. Pointing at <repo>/plugins instead lets pi discover nested SKILL.md files recursively.
