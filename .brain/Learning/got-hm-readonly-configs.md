---
type: Learning
confirmed: 2026-12-09
kind: Gotcha
name: got-hm-readonly-configs
status: current
title: Home Manager config files are read-only links
ABOUT:
  - "[[Module/modules/home/gh.nix]]"
TAGGED:
  - "[[Topic/git]]"
---

`gh config set` and `gh auth setup-git` fail (so did `npm config set`/`npm login` while npm.nix managed ~/.npmrc, until 2026-12-09); change programs.gh.settings / accounts in gh.nix instead. gh.nix already generates the credential helper lines setup-git would add.
