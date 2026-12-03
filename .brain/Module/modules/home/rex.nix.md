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

Rex terminal CLI. programs.rex.windowsCli (set only on WSL) routes rex/rex-open to the Windows rex.com via interop; native Rex elsewhere. Installs Rex's Claude Code skill and SessionStart hook.
