---
type: Session
agent: claude
date: 2026-12-08
name: 2026-12-08-claude-audit
request: |-
  Audit the whole config: fix bugs, cross-platform assumptions, slow derivations, poor structure and suboptimal settings, keeping the pi, Claude and Codex agent settings intact; commit and push to main.
started: 2026-12-08T03:30
PRODUCED:
  - "[[Learning/dec-audit-defaults]]"
  - "[[Learning/fact-ci-setup-nix]]"
---

Fixed: login bash sourced ~/.bashrc twice (every hook ran twice); fnox.toml's lf profile named a Doppler secret that doesn't exist (GITHUB_ENTERPISE_TOKEN); mise had no zsh hook, so the Macs never activated it; CI's daemon-restart race. Faster: NixOS and Home Manager manuals off (WSL system eval 18 s/1.07 GB -> 11-14 s/0.91 GB), yazi without its 450 MB of preview tools, CI builds every missing check in one nix build and one push, weekly nh clean. Settings: git defaults, fzf keys, bash history, fnox hook in both shells, nixd reads nix-darwin options on the Macs. Agent settings untouched. Switched rodat and ran cache-push.
