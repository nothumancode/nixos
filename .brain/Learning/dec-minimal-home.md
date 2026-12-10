---
type: Learning
confirmed: 2026-12-09
kind: Decision
name: dec-minimal-home
status: current
title: The Home Manager config was replaced in place by a minimal one (agents, git, direnv, micro, Doppler), with no language runtime on PATH
ABOUT:
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/micro/default.nix]]"
  - "[[Tool/atuin]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/doppler]]"
  - "[[Tool/micro]]"
  - "[[Tool/pi]]"
SUPERSEDES:
  - "[[Learning/conv-cache-push]]"
  - "[[Learning/dec-cns-port]]"
  - "[[Learning/dec-fnox-toml-link]]"
  - "[[Learning/dec-keep-neovim]]"
  - "[[Learning/dec-no-mason]]"
  - "[[Learning/dec-no-package-modules]]"
  - "[[Learning/dec-remove-agent-browser-and-mise]]"
  - "[[Learning/dec-rex-windows-cli]]"
  - "[[Learning/dec-sandbox-image-contents]]"
  - "[[Learning/dec-sops-removed]]"
  - "[[Learning/dec-tooling-cut]]"
  - "[[Learning/fact-fnox-anthropic-rule]]"
  - "[[Learning/fact-gcloud]]"
  - "[[Learning/fact-neovim-keys]]"
  - "[[Learning/fact-nix-run-state]]"
  - "[[Learning/fact-relate-module]]"
  - "[[Learning/fact-uv-scripts]]"
  - "[[Learning/got-fnox-glob]]"
  - "[[Learning/got-fnox-logs]]"
  - "[[Learning/got-fnox-sync-vs-reencrypt]]"
  - "[[Learning/got-rex-wsl]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/editor]]"
  - "[[Topic/layout]]"
---

The user asked (2026-12-09) for "a very trimmed down version of this with barely nothing apart from agent tooling - the bare minimum for software development and Claude code and pi as coding agents. Secret management through doppler", from scratch, with "no language runtimes globally, so all those dependencies are forcefully project specific", and no API-key wrappers: "I login as needed to those tools". The agent first built it as a separate flake in minimal/; the user corrected: "Why inside minimal? This is a home manager replacement, not a new folder". So it replaced modules/home for every machine and the sandbox.

Removed with their inputs and docs: Codex, Neovim, fnox (fnox.toml, its proxy rules, pkgs/fnox), relate's Home Manager module and skills (packages.relate stays, for the brain script), wit, cns, Rex (the WSL Windows CLI, the Beelink's LAN bridge), mise, npm's work registry, uv, python3, Node.js, gcloud, age, cachix and cache-push, fzf, wget, zip, man-db, and the agents' settings, MCP servers and pi packages. perl left NixOS's default packages. Machines only pull from nixos-rodat; CI is the only push. To bring something back, take its files from main before this change (f8592de) and say why a dev shell or nix run won't do (AGENTS.md, "Keep the config small"). Reasons per file: the config-notes skill.

Later the same day the user asked: "Remove dg. Include atuin too please". dg went (`doppler secrets get NAME --plain` does the same). atuin is on every machine through machine.nix, not in the sandbox: about 90 MiB, for shell history that agents there don't use.

On 2026-12-10 the agents gained the only settings of ours, which connect them to atuin: Claude Code's Bash hooks and MCP server through Home Manager's programs.claude-code, and two pi extensions (dec-atuin-claude-code).
