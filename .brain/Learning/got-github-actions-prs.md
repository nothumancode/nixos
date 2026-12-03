---
type: Learning
confirmed: 2026-12-03
kind: Gotcha
name: got-github-actions-prs
status: current
title: GitHub Actions limits for workflow-made PRs
ABOUT:
  - "[[Tool/github-actions]]"
  - "[[Workflow/update-package]]"
  - "[[Workflow/update-pkgs]]"
TAGGED:
  - "[[Topic/ci]]"
---

GitHub never starts workflows for a PR opened by another workflow, so update-package runs its own builds. Scheduled workflows only run from main. Letting Actions create PRs needed the nothumancode org setting first, then the repo checkbox; leave fork-PR workflow options off.
