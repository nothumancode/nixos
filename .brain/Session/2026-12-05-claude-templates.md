---
type: Session
agent: claude
date: 2026-12-05
name: 2026-12-05-claude-templates
request: |-
  A templates folder of flake templates for people and agents: generic, a dendritic module with optional Home Manager, uv with nixpkgs-python, bun, rust and a dev environment; every project template with an AGENTS.md saying all tooling goes through Nix, pure where possible, and that agents decide tools and pure or impure without asking.
started: 2026-12-05T15:40
PRODUCED:
  - "[[Learning/dec-templates]]"
  - "[[Learning/fact-nix-fmt-tree]]"
  - "[[Learning/got-cloud-session-github]]"
  - "[[Learning/open-bun2nix-upstream]]"
  - "[[Learning/open-ci-daemon-race]]"
  - "[[Learning/open-templates-ci]]"
WORKED_ON:
  - "[[Cache/nixpkgs-python.cachix.org]]"
  - "[[Module/modules/binary-caches/default.nix]]"
  - "[[Module/modules/flake/systems.nix]]"
  - "[[Module/modules/flake/templates.nix]]"
  - "[[Workflow/templates]]"
---

templates/{generic,dev-env,module,uv,bun,rust} as flake.templates (modules/flake/templates.nix), with check templates-agents-md keeping the shared part of the AGENTS.md files identical, .github/workflows/templates.yml testing each from scratch on Ubuntu and macOS plus every host with the module template, nixpkgs-python's cache in _caches.nix, and the repo formatter moved to nixfmt-tree. Then, at the user's request, improvements from a review: the uv template normalizes the project name (my_app broke the build), the AGENTS.md files say how to run one-off tools, when the dev shell is loaded and what done means, every .gitignore keeps .env out, and templates.yml waits for the Nix daemon on macOS. Built and checked on x86_64-linux in a cloud session; macOS only evaluated.
