---
type: Learning
confirmed: 2026-12-08
kind: Fact
name: fact-ci-setup-nix
status: current
title: Every CI job sets up Nix through .github/actions/setup-nix, which never restarts the daemon
ABOUT:
  - "[[Workflow/build]]"
  - "[[Workflow/dependabot]]"
  - "[[Workflow/sandbox-image]]"
  - "[[Workflow/templates]]"
  - "[[Workflow/update-package]]"
TAGGED:
  - "[[Topic/ci]]"
---

The composite action runs install-nix-action (with the job's GitHub token, for API rate limits) and appends the binary caches from modules/caches.nix to the runner user's ~/.config/nix/nix.conf. install-nix-action makes that user trusted, so the daemon accepts them from the client. Restarting the daemon after editing /etc/nix/nix.conf, as the workflows used to, returned on macOS before it listened again, and the next nix command failed with "opening lock file /nix/var/nix/db/big-lock: Permission denied". Dependabot watches .github/actions/* too.

build.yml evaluates every check once, builds the ones nixos-rodat lacks in one `nix build --keep-going` and pushes all that built in one cachix call, so one failing configuration (the Macs' capnweb-shell tests) no longer stops the rest being cached.
