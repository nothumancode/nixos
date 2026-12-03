---
type: Learning
confirmed: 2026-12-03
kind: Open
name: open-macs-unbuilt
status: open
title: "The Macs don't build yet: capnweb-shell's tests fail on macOS"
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

darwinConfigurations.studio and .mini evaluate, but CI's macOS job has failed on every run on main since at least 2026-12-03: 14 of capnweb-shell's own tests (cns, from the capnshell input) fail on Darwin with "No paired device is saved as studio"; Linux passes. The capnshell lock was already upstream's latest, so the fix belongs in capnshell; skipping its tests here would hide a possible real bug on the Macs.

Until main builds on macOS, update-package.yml lets a macOS failure through (continue-on-error) and reports it at the top of the update PR. Remove that once macOS passes.
