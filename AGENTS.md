# Notes for coding agents

NixOS, nix-darwin and Home Manager config; `README.md` describes the layout.
`CLAUDE.md` links here.

- Apply changes with `rebuild` (`nh os switch` on NixOS, `nh darwin switch` on
  the Macs). Flakes only see files git tracks, so `git add -N` new files first.
- The layout is plain NixOS, nix-darwin and Home Manager (README.md, Layout);
  there is no flake-parts and nothing is imported automatically. `flake.nix`
  lists every machine and every output. A NixOS host is `modules/nixos.nix`
  plus its file under `hosts/`; the Macs are `modules/darwin.nix`; both import
  `modules/common.nix` and give the user `modules/home/machine.nix`. A new
  module only takes effect once something imports it: a Home Manager feature
  is one file in `modules/home/`, listed in the `imports` of `core.nix` or
  `machine.nix`.
- No comments in `.nix` files. The code says what it does through names,
  `let` bindings, options with a `description` and `lib.assertMsg`; why it
  does it goes in the `config-notes` skill
  (`.agents/skills/config-notes/SKILL.md`), under the file's path. Read a
  file's notes before changing it, change them with the code, and delete the
  notes of code that goes. A template's notes go in its `AGENTS.md`.
- Dependencies are explicit. `inputs` (the flake's inputs) is the only extra
  module argument. A host's user and configuration name are the options
  `host.user` and `host.configName` (`modules/common.nix`). A module that
  sets or reads another module's options imports it, even when something
  else already does: a path is loaded once however often it is imported.
- Keep the config small. It holds what every machine needs whatever the
  project: shells, git, the editor, the agents, secrets and Nix itself.
  Toolchains, package managers and tools that a project can bring itself
  (Bun, Rust, devenv, dotenvx, a database) go in that project's dev shell,
  which direnv loads (`templates/` has starting points), not here. Before
  adding a tool, say why a dev shell or `nix run nixpkgs#<tool>` won't do.
- Where a program comes from, first match wins: its flake's Home Manager module
  (add the input, with `inputs.nixpkgs.follows = "nixpkgs"` unless it must pin
  its own; wit in `modules/home/core.nix`); a package from its flake or
  nixpkgs; otherwise, or when nixpkgs lags, upstream's release binary packaged
  in `pkgs/<name>/` (`pkgs/fnox`, `pkgs/relate`), with an `update.sh` that
  finds and pins the latest version.
- `packages.nix` holds the `nix run .#<name>` packages (`nix run
  github:nothumancode/nixos#<name>` elsewhere): the agents with this config
  (claude, codex, pi) and the programs packaged in `pkgs/`. CI caches each as
  the check `package-<name>`. Add one only for another agent or another
  `pkgs/` program.
- One config, two platforms: x86_64-linux (NixOS, NixOS-WSL, sandboxes) and
  aarch64-darwin (the Macs). A change to `modules/home` or `modules/common.nix`
  reaches both, so check that every configuration still evaluates:
  `nix flake check --no-build --all-systems` works from any machine. Format with
  `nix fmt .`. Guard platform-specific code with
  `pkgs.stdenv.hostPlatform.isDarwin`/`isLinux` (or `$OSTYPE` in scripts).
- `modules/home/core.nix` is the portable part (shells, editor, agents, CLI
  tools), which sandboxes get on its own; keep anything that needs a secret, a
  login or a background service out of it and in `modules/home/machine.nix`.
- After every successful `rebuild`, run `cache-push`. It uploads the result to
  nixos-rodat.cachix.org, our binary cache, skipping whatever is already there
  or on cache.nixos.org. It needs no sudo, and is part of finishing the change.
- CI (`.github/workflows/build.yml`) also builds every configuration and package
  on pushes to main and on pull requests, each on a runner of its own system
  (Ubuntu, macOS), and pushes it to nixos-rodat. It takes the list from the
  flake's `checks`, which `flake.nix` generates from `nixosConfigurations`,
  `darwinConfigurations`, `homeConfigurations` and `packages`, so a new host
  is cached without editing CI. Keep it that way: don't hard-code
  configurations in the workflow.
- Sandboxes (Modal, Vercel) don't switch: they start from the image in
  `hosts/sandbox`, which `.github/workflows/sandbox-image.yml` publishes on
  pushes to main. Change the sandbox through `modules/home/core.nix` or
  `hosts/sandbox`, and test with `nix build .#sandbox-image && ./result | docker load`.
- `modules/caches.nix` is the only list of binary caches. Add or change caches
  there and nowhere else, and don't run `cachix use`. CI reads it too.
- `templates/` holds the flake templates for new projects (README.md,
  Templates; `templates/default.nix` lists them); each template's `AGENTS.md`
  must keep its shared part identical to the others'
  (check `templates-agents-md`). Test a change with
  `nix flake new /tmp/x -t .#<name>`, then `git init`, `git add -A` and
  `nix flake check` there.
- Skills in `.agents/skills/` (also linked from `.claude/skills/`):
  `config-notes` holds the reasons behind each file's settings;
  `machine-setup` sets up, checks or repairs a machine; `knowledge` reads and
  records the knowledge graph.

## Knowledge graph

`.brain/` holds what agents have learned here that the repo doesn't show: a
Relate graph stored as markdown notes, one per learning, module, tool, host,
secret or session, linked to each other. The `knowledge` skill
(`.agents/skills/knowledge/SKILL.md`) explains how to read and write it. Keeping
it current is part of finishing every change, like `cache-push`:

- Before starting, run `.agents/skills/knowledge/scripts/brain brief` and follow
  its conventions; before changing something, read what is known about it.
- Record what a later agent would otherwise have to rediscover: the cause of a
  failure that took digging, a decision the user made and why, a constraint
  outside the repo (accounts, Windows, the network), or work left open. Put a
  fact where it belongs instead when there is such a place: `config-notes`,
  the code, `README.md`, or a skill.
- Edit, don't add: update the learning that covers it, re-date it when you
  confirm it again, mark a replaced one superseded, and delete Open items once
  done.
- Use the `brain` script, never a long-running relate (`relate serve`, an MCP
  server) on `.brain`: the store takes one writer at a time.
- Commit `.brain` with the change it describes. No secrets, tokens or personal
  details such as email addresses.
- Agents with a memory of their own (Claude Code's auto-memory, for one) keep
  facts about this repo in `.brain`, so every agent sees them.
