---
type: Module
classes:
  - homeManager
feature: agent-browser
name: modules/home/agent-browser.nix
run: nix run .#agent-browser
status: uncommitted (2026-12-06)
CONFIGURES:
  - "[[Tool/agent-browser]]"
  - "[[Tool/obscura]]"
USES:
  - "[[Package/obscura]]"
---

agent-browser wrapper (Obscura default, agent-safe defaults, lazy engines, system CA bundle) and its agent skill for Claude Code, Codex and pi; in homeManager.core. Also nix run .#agent-browser.
