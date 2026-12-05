---
type: Learning
confirmed: 2026-12-05
kind: Open
name: open-templates-ci
status: open
title: The templates workflow has not run yet; the templates were only built on x86_64-linux
ABOUT:
  - "[[Workflow/templates]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/macos]]"
---

Checked 2026-12-05 in a cloud session: every template was created, checked, built and its dev shells entered on x86_64-linux; aarch64-darwin and aarch64-linux were only evaluated (nix flake check --no-build --all-systems). .github/workflows/templates.yml builds them on macOS too, on its first run. Fix what it finds, then delete this item. aarch64-linux has no runner here.
