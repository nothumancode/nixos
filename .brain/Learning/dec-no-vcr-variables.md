---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-no-vcr-variables
status: current
title: VCR_REPOSITORY and VERCEL_PROJECT_ID aren't needed
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Tool/vercel]]"
  - "[[Workflow/sandbox-image]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/sandbox]]"
  - "[[Topic/secrets]]"
---

The user doesn't need them (2026-12-03), so they stay out of fnox.toml and the repository variables. sandbox-image.yml then skips its Vercel VCR steps and publishes to GHCR only.
