---
type: Learning
confirmed: 2026-12-02
kind: Gotcha
name: got-hm-readonly-configs
status: current
title: Home Manager config files are read-only links
ABOUT:
  - "[[Module/modules/home/gh.nix]]"
  - "[[Module/modules/home/npm.nix]]"
TAGGED:
  - "[[Topic/git]]"
---

`gh config set`, `gh auth setup-git`, `npm config set`/`npm login` fail; change programs.gh.settings / accounts in gh.nix or npm.nix instead. gh.nix already generates the credential helper lines setup-git would add.
