---
type: Workflow
name: update-pkgs
path: .github/workflows/update-pkgs.yml
status: committed
trigger: cron 23 5 * * * (daily 05:23 UTC), workflow_dispatch
CALLS:
  - "[[Workflow/update-package]]"
RUNS_ON:
  - "[[Tool/github-actions]]"
---

Finds every pkgs/*/update.sh and calls update-package once per package.
