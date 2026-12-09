---
type: Module
classes:
  - homeManager
name: modules/home/npm.nix
status: removed 2026-12-09
CONFIGURES:
  - "[[Tool/npm]]"
NEEDS_SECRET:
  - "[[Secret/GHE_NPM_TOKEN]]"
---

Read-only ~/.npmrc for the leadforensics GHE npm registry; token ${GHE_NPM_TOKEN} from the environment.
