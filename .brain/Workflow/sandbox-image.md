---
type: Workflow
name: sandbox-image
path: .github/workflows/sandbox-image.yml
status: committed
trigger: push to main, workflow_dispatch
BUILDS:
  - "[[Host/sandbox]]"
NEEDS_SECRET:
  - "[[Secret/VERCEL_TEAM_ID]]"
PUSHES_TO:
  - "[[Tool/ghcr]]"
RUNS_ON:
  - "[[Tool/github-actions]]"
---

Publishes the sandbox image, tagged with the commit and latest, to GHCR. Its Vercel VCR steps stay skipped: they need repository variables the user doesn't need (2026-12-03).
