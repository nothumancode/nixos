---
type: Session
agent: claude-code
date: 2026-12-09
name: 2026-12-09-claude-minimal-home
request: |-
  A very trimmed-down Home Manager setup with little beyond agent tooling: the bare minimum for software development, Claude Code and pi as the agents, secrets through Doppler. From scratch, not pushed; no language runtimes globally; a lighter editor with syntax highlighting, formatters and completions for Nix, Python, TypeScript and Bash (micro or nano). Then, after a first version in minimal/: "Why inside minimal? This is a home manager replacement, not a new folder". Later: "Remove dg. Include atuin too please". Then (2026-12-10): "Yes and I'll also login to the cloud and I want claude code to get the atuin setup in full including hooks and the MCP server". Then: "Connect pi".
started: 2026-12-09T20:00
PRODUCED:
  - "[[Learning/dec-atuin-claude-code]]"
  - "[[Learning/dec-minimal-home]]"
  - "[[Learning/got-cloud-session-root-profile]]"
  - "[[Learning/open-minimal-home]]"
WORKED_ON:
  - "[[Learning/conv-cache-push]]"
  - "[[Learning/conv-config-notes]]"
  - "[[Learning/conv-explicit-dependencies]]"
  - "[[Learning/conv-machine-setup]]"
  - "[[Learning/conv-nix-run-package]]"
  - "[[Learning/conv-program-source]]"
  - "[[Learning/conv-secrets-handling]]"
  - "[[Learning/dec-api-keys-no-wif]]"
  - "[[Learning/dec-beelink-into-repo]]"
  - "[[Learning/dec-cns-port]]"
  - "[[Learning/dec-fnox-toml-link]]"
  - "[[Learning/dec-keep-neovim]]"
  - "[[Learning/dec-no-mason]]"
  - "[[Learning/dec-no-package-modules]]"
  - "[[Learning/dec-remove-agent-browser-and-mise]]"
  - "[[Learning/dec-rex-windows-cli]]"
  - "[[Learning/dec-sandbox-image-contents]]"
  - "[[Learning/dec-sandbox-preactivated]]"
  - "[[Learning/dec-sops-removed]]"
  - "[[Learning/dec-tooling-cut]]"
  - "[[Learning/dec-uv-no-python-downloads]]"
  - "[[Learning/dec-zscaler-option]]"
  - "[[Learning/fact-fnox-anthropic-rule]]"
  - "[[Learning/fact-gcloud]]"
  - "[[Learning/fact-neovim-keys]]"
  - "[[Learning/fact-nix-run-state]]"
  - "[[Learning/fact-relate-module]]"
  - "[[Learning/fact-uv-scripts]]"
  - "[[Learning/got-fnox-glob]]"
  - "[[Learning/got-fnox-logs]]"
  - "[[Learning/got-fnox-sync-vs-reencrypt]]"
  - "[[Learning/got-hm-readonly-configs]]"
  - "[[Learning/got-npm-classic-token]]"
  - "[[Learning/got-pi-auth-precedence]]"
  - "[[Learning/got-rex-wsl]]"
  - "[[Learning/got-secret-stray-quote]]"
  - "[[Learning/got-systemd-user-env]]"
  - "[[Learning/open-beelink-host]]"
  - "[[Learning/open-macs-unbuilt]]"
  - "[[Learning/pref-languages-editor]]"
  - "[[Learning/pref-per-project-tooling]]"
  - "[[Module/flake.nix]]"
  - "[[Module/modules/home/atuin.nix]]"
  - "[[Module/modules/home/claude-code.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/machine.nix]]"
  - "[[Module/modules/home/micro/default.nix]]"
  - "[[Module/modules/nixos.nix]]"
  - "[[Module/packages.nix]]"
---

Replaced modules/home in place for every machine and the sandbox image. core.nix: Claude Code, pi, gitMinimal and gh, direnv with nix-direnv, ripgrep, fd, jq, bash, zsh, micro with mlsp (nil, ty, TypeScript 7 tsc) and format on save, and a build-time guard against runtimes on PATH; machine.nix adds Doppler. Removed Codex, Neovim, fnox, relate's module, wit, cns, Rex, mise, npm, gcloud, cachix and cache-push with their inputs; perl left NixOS's defaults. Built the WSL system and the sandbox home and image here, and tested micro; the Macs and the Beelink only evaluate. Pushed to claude/modest-planck-ck08ye as pull request #14. Then removed dg and added atuin to every machine (modules/home/atuin.nix, imported by machine.nix); tested recording in bash and zsh, and Ctrl-R and Up arrow search; pushed to the same pull request. On 2026-12-10, after the user merged PR #14, added atuin's daemon, thread capture and Claude Code wiring (modules/home/claude-code.nix, dec-atuin-claude-code), an atuin login check and daemon check in the machine-setup doctor, and pushed it on the same branch name with a new pull request. An activation test as root broke this session's shell until the container restarted (got-cloud-session-root-profile). Then connected pi to atuin the same way (two extensions in ~/.pi/agent/extensions), tested against a fake model, and added it to the same pull request.
