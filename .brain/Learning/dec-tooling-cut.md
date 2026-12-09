---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-tooling-cut
status: superseded
title: |-
  Removed 2026-12-08: tmux, dotenvx with op, mcpfs, lazy bun and devenv, yazi, bat, eza, and the nix run packages for Neovim and tmux
ABOUT:
  - "[[Module/modules/1password.nix]]"
  - "[[Module/modules/home/core.nix]]"
  - "[[Module/modules/home/dotenvx.nix]]"
  - "[[Module/modules/home/mcpfs.nix]]"
  - "[[Module/modules/home/tmux/default.nix]]"
  - "[[Module/packages.nix]]"
  - "[[Package/dotenvx]]"
  - "[[Package/mcpfs]]"
  - "[[Tool/1password]]"
  - "[[Tool/dotenvx]]"
  - "[[Tool/mcpfs]]"
  - "[[Tool/tmux]]"
SUPERSEDES:
  - "[[Learning/dec-dotenvx-custom-build]]"
  - "[[Learning/dec-op-cli]]"
  - "[[Learning/dec-tmux-keys]]"
  - "[[Learning/fact-dotenvx-custom-builds]]"
  - "[[Learning/fact-mcpfs]]"
  - "[[Learning/fact-tmux-features]]"
  - "[[Learning/got-dotenvx-armor-tls]]"
TAGGED:
  - "[[Topic/layout]]"
  - "[[Topic/packaging]]"
  - "[[Topic/secrets]]"
  - "[[Topic/terminal]]"
---

Chosen by the agent under pref-per-project-tooling, from use on rodat, the only machine this config has been switched on (shell history of about 2,450 commands, agent transcripts, state directories). tmux: its last saved session was 2026-12-02, the evening it was set up; the user works in Rex since; the module was 590 lines plus five scripts, hooks in Claude Code and a pi extension. dotenvx: fifteen commands in one sitting on 2026-12-04 and none since, against a custom-build pipeline that needed DOTENVX_TOKEN, a GitHub release mirror and a nightly update that failed; a project that wants it installs it. op (modules/1password.nix) existed for dotenvx's 1password commands; on WSL, Windows' op.exe is still callable through interop. mcpfs was never in a profile and was run once. bun (ten commands, starting ad-hoc projects) and devenv (--help once) come from a project's dev shell, so the lazy launcher (_lazy.nix) went. yazi three runs; bat and eza none. `nix run .#neovim` was run once and `.#tmux` never.

Kept, and why: mise (the user asked for it on 2026-12-07), Doppler (in use; secrets were being copied into it from fnox), npm with the work registry (credentials are per user, not per project), python3 and uv (Neovim carries them anyway, and agents script with python3), Docker Engine, gcloud (fnox's KMS), wit, relate, the templates. To bring one back, take its files from commit 6a1d6d5 and import the module from core.nix or machine.nix. Left outside the repo: DOTENVX_TOKEN in fnox.toml, the dotenvx-v* GitHub releases, ~/.local/state/lazy and ~/.local/state/tmux on machines.
