---
type: Module
classes:
  - homeManager
feature: npm
name: modules/home/npm.nix
status: committed
CONFIGURES:
  - "[[Tool/npm]]"
NEEDS_SECRET:
  - "[[Secret/GHE_NPM_TOKEN]]"
---

Read-only ~/.npmrc for the leadforensics GHE npm registry; token ${GHE_NPM_TOKEN} from the environment.
