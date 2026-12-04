---
type: Learning
confirmed: 2026-12-04
kind: Open
name: open-dotenvx-nightly
status: open
title: dotenvx's nightly update fails on a new version until pkgs/dotenvx/update.sh runs locally
ABOUT:
  - "[[Package/dotenvx]]"
  - "[[Secret/DOTENVX_TOKEN]]"
  - "[[Workflow/update-package]]"
  - "[[Workflow/update-pkgs]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/packaging]]"
---

A new version needs builds requested with DOTENVX_TOKEN and a release upload, and update-pkgs.yml has neither: no DOTENVX_TOKEN secret, and its update job only reads contents. So update.sh exits 1 there once upstream's installer moves past the pinned version (3.0.0-rc4 on 2026-12-04; 3.0.0 is planned for 2026-12-15). Run `pkgs/dotenvx/update.sh` on a machine with the token in fnox and gh logged in, then rebuild.

To automate it, the user would have to accept DOTENVX_TOKEN as a repository secret (it also reaches the account's Armor keys) and the update job getting contents: write plus GH_TOKEN. Raised with the user 2026-12-04; not chosen.
