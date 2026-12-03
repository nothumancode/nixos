---
type: Learning
confirmed: 2026-12-02
kind: Fact
name: fact-cachix-ci-token
status: current
title: CI's CACHIX_AUTH_TOKEN is a repository secret
ABOUT:
  - "[[Secret/CACHIX_AUTH_TOKEN]]"
  - "[[Workflow/build]]"
RECORDED_IN:
  - "[[Document/readme]]"
TAGGED:
  - "[[Topic/caching]]"
  - "[[Topic/ci]]"
  - "[[Topic/secrets]]"
---

A cache-scoped write token was recommended over the personal one (which can manage the whole Cachix account). The cache is public.
