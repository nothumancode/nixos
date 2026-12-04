---
type: Learning
confirmed: 2026-12-04
kind: Decision
name: dec-dotenvx-rc-armor
status: superseded
title: dotenvx is the 3.0 release candidate's Armor build, in homeManager.core
ABOUT:
  - "[[Module/modules/home/dotenvx.nix]]"
  - "[[Package/dotenvx]]"
  - "[[Profile/homeManager.core]]"
  - "[[Tool/dotenvx]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/secrets]]"
---

The user asked (2026-12-04) for dotenvx as `curl -sfS 'https://dotenvx.sh?add=armor&version=3.0.0-rc2' | sh` gives it, through Home Manager. That is the prebuilt armor preset (default features plus Armor), so no login or custom build is needed; pkgs/dotenvx pins it, and update.sh follows install.dotenvx.com/install/VERSION, the installer's default, which already includes release candidates (3.0.0-rc4 that day). Upstream plans 3.0.0 for 2026-12-15.

The agent put it in core rather than machine, like fnox: installing needs no secret, and keys come from .env.keys, DOTENV_PRIVATE_KEY* or an Armor login only when used. Telemetry is off unless DOTENVX_NO_TELEMETRY is set to something other than true (only "true" disables it).
