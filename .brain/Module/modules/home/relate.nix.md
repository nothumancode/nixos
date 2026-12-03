---
type: Module
classes:
  - homeManager
feature: relate
name: modules/home/relate.nix
run: nix run .#relate
status: committed
CONFIGURES:
  - "[[Tool/relate]]"
USES:
  - "[[Package/relate]]"
---

relate CLI and its agent skill for each agent Home Manager configures; in homeManager.core since 2026-12-03 for the knowledge graph. Also nix run .#relate.
