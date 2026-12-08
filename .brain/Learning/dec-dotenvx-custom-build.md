---
type: Learning
confirmed: 2026-12-04
kind: Decision
name: dec-dotenvx-custom-build
status: superseded
title: dotenvx is 3.0 with Armor, 1Password and protect, without telemetry, mirrored to a GitHub release here, in homeManager.core
ABOUT:
  - "[[Module/modules/home/dotenvx.nix]]"
  - "[[Package/dotenvx]]"
  - "[[Profile/homeManager.core]]"
  - "[[Secret/DOTENVX_TOKEN]]"
  - "[[Tool/dotenvx]]"
SUPERSEDES:
  - "[[Learning/dec-dotenvx-rc-armor]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/secrets]]"
---

The user asked (2026-12-04) for the features of `curl -sfS 'https://dotenvx.sh?version=3.0.0-rc2' | sh` then `dotenvx install --add armor,1password,protect --remove telemetry`, and put DOTENVX_TOKEN in fnox. sources.json lists `add` and `remove`; update.sh works out the build from that version's catalog.json, requests the builds, and uploads them with their .sha256 and LICENSE to the release dotenvx-v<version> on nothumancode/nixos (a prerelease, not marked latest), which package.nix fetches. The release is public, as is the cache; the binaries are BSD-3-Clause (LICENSE in their npm packages), so they ship with LICENSE.

First rc2, as asked; the same day the user asked to move to rc4 (feature IDs unchanged), which update.sh did in about 3 minutes (three builds side by side). The dotenvx-v3.0.0-rc2 release is left in place, unreferenced. It stays in homeManager.core like fnox: installing needs no secret. Without telemetry in the build, the DOTENVX_NO_TELEMETRY wrapper went. op comes from modules/1password.nix (dec-op-cli).
