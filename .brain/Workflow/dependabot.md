---
type: Workflow
name: dependabot
path: .github/dependabot.yml
status: committed
trigger: weekly
RUNS_ON:
  - "[[Tool/dependabot]]"
---

Updates the commit-pinned GitHub Actions.
