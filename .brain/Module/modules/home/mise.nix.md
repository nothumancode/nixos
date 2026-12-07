---
type: Module
classes:
  - homeManager
feature: mise
name: modules/home/mise.nix
status: applied
CONFIGURES:
  - "[[Tool/mise]]"
---

Upstream mise installer and Bash activation on machines. Also exposed to downstream flakes via flakeModules.mise and homeManagerModules.mise.
