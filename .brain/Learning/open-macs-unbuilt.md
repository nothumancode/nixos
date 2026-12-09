---
type: Learning
confirmed: 2026-12-09
kind: Open
name: open-macs-unbuilt
status: open
title: The Macs have never built from this repo; CI's macOS job failed on capnweb-shell until it was removed
ABOUT:
  - "[[Host/mini]]"
  - "[[Host/studio]]"
  - "[[Tool/cns]]"
  - "[[Workflow/build]]"
  - "[[Workflow/update-package]]"
RECORDED_IN:
  - "[[Document/ledger]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/macos]]"
---

darwinConfigurations.studio and .mini evaluate, but no Mac has built or switched from this repo. CI's macOS job failed on every run on main from 2026-12-03: 14 of capnweb-shell's own tests (cns, from the capnshell input) failed on Darwin with "No paired device is saved as studio". The 2026-12-09 trim (dec-minimal-home) removed capnshell, so the next macOS run on main shows whether the Macs build.

Until main builds on macOS, update-package.yml lets a macOS failure through (continue-on-error) and reports it at the top of the update PR. Remove that once macOS passes; delete this item once a Mac has switched.
