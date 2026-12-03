---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-vcr-timing
status: current
title: Vercel image readiness and start times
ABOUT:
  - "[[Host/sandbox]]"
  - "[[Tool/vercel]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/performance]]"
  - "[[Topic/sandbox]]"
---

A freshly pushed VCR image is "not ready" for a minute or two; the first sandbox from it takes ~13 s, later ones ~2.3 s (first command 0.4 s).
