---
type: Learning
confirmed: 2026-12-02
kind: Decision
name: dec-ci-pinned-actions
status: current
title: CI actions pinned to commits; Dependabot keeps them current
ABOUT:
  - "[[Workflow/build]]"
  - "[[Workflow/dependabot]]"
TAGGED:
  - "[[Topic/ci]]"
---

The build job holds a token that can write to the cache. Dependabot PRs get no repository secrets, so they build without pushing.
