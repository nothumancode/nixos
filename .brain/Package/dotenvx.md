---
type: Package
name: dotenvx
path: pkgs/dotenvx
source: custom builds from install.dotenvx.com (Armor, 1Password, protect, no telemetry), mirrored to the repo's GitHub release dotenvx-v<version>; 3.0.0-rc4 since 2026-12-04
status: uncommitted (2026-12-04)
update: pkgs/dotenvx/update.sh
PROVIDES:
  - "[[Tool/dotenvx]]"
---

nixpkgs has only the 1.x npm package. The 3.0 binaries come from install.dotenvx.com, which publishes only its default and armor builds, so update.sh requests ours and copies them to a release here.
