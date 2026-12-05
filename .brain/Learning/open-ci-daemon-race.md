---
type: Learning
confirmed: 2026-12-05
kind: Open
name: open-ci-daemon-race
status: open
title: build.yml and update-package.yml can fail on macOS right after restarting the Nix daemon
ABOUT:
  - "[[Workflow/build]]"
  - "[[Workflow/templates]]"
  - "[[Workflow/update-package]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/macos]]"
---

The step that adds the binary caches restarts the daemon with `launchctl kickstart -k`, which returns before the daemon listens again. The next nix command then falls back to the local store and fails with "opening lock file /nix/var/nix/db/big-lock: Permission denied" (templates.yml's first macOS run, 2026-12-05). templates.yml now waits for `nix store info` to succeed; build.yml and update-package.yml still have the bare restart. Copy that wait into them, then delete this item.
