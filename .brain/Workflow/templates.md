---
type: Workflow
name: templates
path: .github/workflows/templates.yml
status: committed
trigger: push to main and pull_request touching templates, weekly schedule, workflow_dispatch
RUNS_ON:
  - "[[Tool/github-actions]]"
---

Creates a project from every template with nix flake new, runs nix flake check and every dev shell (Ubuntu and macOS). Pushes nothing. Weekly because templates ship no flake.lock.
