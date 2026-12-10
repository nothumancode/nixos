---
type: Module
classes:
  - homeManager
name: modules/home/micro/default.nix
status: committed
CONFIGURES:
  - "[[Tool/micro]]"
  - "[[Tool/mlsp]]"
---

micro as EDITOR, with the mlsp plugin (nil, ty, TypeScript 7 tsc), a format-on-save plugin and nixfmt, ruff, shfmt and shellcheck on its PATH; languageTools turns the plugins off (the sandbox).
