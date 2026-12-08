---
type: Learning
confirmed: 2026-12-03
kind: Fact
name: fact-mcpfs
status: superseded
title: mcpfs is Linux-only and tracks upstream main
ABOUT:
  - "[[Module/modules/home/mcpfs.nix]]"
  - "[[Package/mcpfs]]"
  - "[[Workflow/update-package]]"
TAGGED:
  - "[[Topic/ci]]"
  - "[[Topic/packaging]]"
---

No upstream releases, so pkgs/mcpfs builds from source and update.sh follows main: expect an update PR (updated in place) whenever main moves; the workflow can skip it if that's too noisy.
