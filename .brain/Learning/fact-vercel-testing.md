---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-vercel-testing
status: current
title: Testing on Vercel sandboxes
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Secret/VERCEL_TOKEN]]"
  - "[[Tool/vercel]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/sandbox]]"
---

Vercel runs the image as built (root, its ENV and WORKDIR, x86_64 VM; Nix's build sandbox works). It was tested through the REST API (/v4/sandboxes, /v2/sandboxes/sessions/<id>/cmd) with VERCEL_TOKEN, VERCEL_TEAM_ID, VERCEL_PROJECT_ID and VCR_REPOSITORY: the Vercel MCP connector isn't authorized for that team. Push with skopeo, username = team ID. The last two aren't kept any more (dec-no-vcr-variables); a new test needs them from Vercel again.
