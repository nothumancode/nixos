---
type: Workflow
name: update-package
path: .github/workflows/update-package.yml
status: committed
trigger: workflow_call
UPDATES:
  - "[[Package/fnox]]"
  - "[[Package/mcpfs]]"
  - "[[Package/relate]]"
---

Runs update.sh on Linux; if changed, builds the affected checks on Linux and macOS, pushes update/<name> and opens/updates a PR titled "<name> old -> new". A closed PR stays closed until a newer release.
