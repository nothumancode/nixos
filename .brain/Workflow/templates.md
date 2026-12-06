---
type: Workflow
name: templates
path: .github/workflows/templates.yml
status: committed
trigger: push to main and pull_request touching templates, weekly schedule, workflow_dispatch
RUNS_ON:
  - "[[Tool/github-actions]]"
---

Creates a project from every template but module with nix flake new, runs nix flake check and every dev shell (Ubuntu and macOS); copies the module template to modules/example.nix and evaluates every NixOS host or Mac with it enabled, Home Manager part included. Pushes nothing. Weekly because templates ship no flake.lock.
