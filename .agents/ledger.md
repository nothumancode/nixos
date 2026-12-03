# Memory ledger

What agents have learned working on this repo that the code, comments, README,
skills and git history don't say. Read it before a task; keep it current as
part of every change (rules in `AGENTS.md`). Each entry starts with the date it
was last confirmed.

## Gotchas

- 2026-12-02 · A shell started before a switch keeps the old environment
  (`__NIXOS_SET_ENVIRONMENT_DONE=1`). Where `NH_FLAKE` is empty, `rebuild` fails
  with "nixos-config was not found": run `nh os switch ~/nixos#rodat`.
- 2026-12-02 · The systemd user manager takes `environment.sessionVariables` from
  PAM only when it starts, so variables added since are missing from user services
  until WSL restarts (seen: `NODE_EXTRA_CA_CERTS` there, `CLOUDSDK_CORE_CUSTOM_CA_CERTS_FILE`
  not). User services that need the Zscaler CA set it themselves, as `cns.nix`
  does.
- 2026-12-02 · Fetcher TLS behind Zscaler: `NIX_GIT_SSL_CAINFO` looks like the fix
  but does nothing (nix-prefetch-git doesn't export `GIT_SSL_CAINFO`). The working
  fix is in `modules/zscaler/default.nix`; if fetchers fail TLS again, check
  `systemctl show nix-daemon -p Environment`.
- 2026-12-02 · Cachix's API reports `permission: Read` for the owner's personal
  token on nixos-rodat, yet pushes work. Not a reason to replace the token.
- 2026-12-03 · Several agent sessions may edit and switch this checkout at once.
  Switch from the working tree (`nh os switch ~/nixos#rodat`), never from a copy
  of it: a copy without another session's edits undoes what that session deployed.
- 2026-12-03 · To prove a refactor changes nothing, compare each check's `drvPath`
  with main's. Moving definitions between modules can reorder list options
  (system-path, home-manager-path) with the same contents. Then build both and
  diff the trees; only fontconfig cache names, keyed by the output path, may differ.

## Decisions

- 2026-12-03 · The dendritic layout was the user's call, on a branch they can
  revert. flake-utils isn't used (flake-parts' `systems`/`perSystem` cover it),
  nor flake-file/allfollow: capnshell must keep its own nixpkgs.

- 2026-12-02 · The config lives in `~/nixos`, owned by the user, so edits need no
  sudo. `/etc/nixos.bak` is the copy from before the move; there's deliberately no
  `/etc/nixos` symlink.
- 2026-12-03 · Agents authenticate with API keys (`secrets/env.yaml` on machines,
  the platform's secrets in sandboxes). Anthropic WIF (`claude-wif.nix`) was
  removed on purpose; don't bring it back.
- 2026-12-03 · Priorities for this setup, in the user's words: reproducible
  environments, quick activation (above all in sandboxes), and a layout agents
  can maintain across every system following Nix best practices.
- 2026-12-03 · Sandbox images are pre-activated at build time (`hosts/sandbox/image.nix`
  links home-files as Home Manager would) rather than running activation at start:
  start-up speed was the user's priority. Neovim's language tools (about 300 MB)
  are off there (`programs.neovim.languageTools`); the image is 1.7 GB.
- 2026-12-03 · The user codes in Python, TypeScript, Nix and Bash and wants Vim keys,
  LSP, completion and format-on-save in as little space as possible. Neovim stays
  (why: top of `neovim/default.nix`); Rust tools were dropped (rustfmt: 1.9 GB).
- 2026-12-03 · The user wants recent tools without long local builds: nixpkgs stays on
  nixos-unstable (the newest cached branch); where it lags, package the release binary
  in `pkgs/` (as fnox) rather than add a flake that compiles.
- 2026-12-03 · Vercel sandboxes run the image as built (root, its ENV and
  WORKDIR, x86_64 VM; Nix's build sandbox works). Test with VERCEL_TOKEN,
  VERCEL_TEAM_ID, VERCEL_PROJECT_ID and VCR_REPOSITORY from sops, through the REST
  API (/v4/sandboxes, /v2/sandboxes/sessions/<id>/cmd): the Vercel MCP connector
  isn't authorized for that team. Push with skopeo, username = team ID.
- 2026-12-03 · A freshly pushed VCR image is "not ready" for a minute or two, and
  the first sandbox from it takes ~13 s; later ones start in ~2.3 s.

## Open

- The Macs (`darwinConfigurations.studio`, `.mini`) evaluate but have never been
  built or switched; the first proof is CI's macOS job or the first switch.
- The sandbox image hasn't run on Modal yet: unknown whether Nix's build sandbox
  works under gVisor (the image falls back; else NIX_CONFIG='sandbox = false').
- TypeScript 7's `tsc --lsp` (27 MB) has no refactorings in 7.0.2; once it does,
  it can replace typescript-language-server (`neovim/default.nix`).
- Whether `cache-push` should run by itself after `rebuild`. For now agents run it,
  and CI pushes every configuration on each push to main.
