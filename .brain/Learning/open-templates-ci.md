---
type: Learning
confirmed: 2026-12-08
kind: Open
name: open-templates-ci
status: open
title: The templates have not yet been built on macOS
ABOUT:
  - "[[Workflow/templates]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/macos]]"
---

First run of .github/workflows/templates.yml (PR #9, 2026-12-05): Ubuntu passed every template. The macOS job failed before any template, on a Nix daemon restart race, now gone: no workflow restarts the daemon (fact-ci-setup-nix). aarch64-darwin builds of the templates are still unconfirmed, and aarch64-linux has no runner here. The module template and its job were removed on 2026-12-08 with the dendritic layout. Fix what the next run finds, then delete this item.
