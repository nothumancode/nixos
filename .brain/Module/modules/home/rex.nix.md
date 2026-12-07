---
type: Module
classes:
  - homeManager
feature: rex
name: modules/home/rex.nix
status: committed
CONFIGURES:
  - "[[Tool/rex]]"
---

Rex terminal CLI, completions, Claude skill and SessionStart hook. The WSL host selects its Windows rex.exe for rex and rex-open, independently of its native Linux service.
