# Notes for coding agents

NixOS and Home Manager config; `README.md` describes the layout. `CLAUDE.md` links
here.

- Apply changes with `rebuild` (`nh os switch` on NixOS, `nh darwin switch` on
  the Macs, `nh home switch` elsewhere). Flakes only see files git tracks, so
  `git add -N` new files first.
- The layout is dendritic (README.md, Layout): every `.nix` file under `hosts/`
  and `modules/` is a flake-parts module and is imported automatically. Every
  new tool or program is a feature: one file that sets
  `flake.modules.<class>.<name>` for each class it applies to (`nixos`,
  `darwin`, `homeManager`), rather than split by platform. Never a plain
  `imports = [ ./x.nix ]`, a separate `home.nix`, or a host edit for something
  that isn't host-specific. Name plain Nix files that aren't modules (data, a
  hardware configuration) with a leading `_`. Inner modules take flake inputs
  from the file's own `{ inputs, ... }:`, never from `specialArgs`. A new Home
  Manager feature only takes effect once a profile (`core` or `machine`) lists
  it. Every module is also a flake output, so other flakes can import it with no
  extra work. `templates/module/example.nix` is a starting point: copy it under
  `modules/` with the feature's name.
- Where a feature's program comes from, first match wins: its flake's Home
  Manager module (add the input, with `inputs.nixpkgs.follows = "nixpkgs"`
  unless it must pin its own; `modules/home/wit.nix`); a package from its flake
  or nixpkgs; otherwise, or when nixpkgs lags, upstream's release binary
  packaged in `pkgs/<name>/` (`pkgs/fnox`, `pkgs/relate`), or a build from
  source there when upstream publishes none (`pkgs/mcpfs`). Each has an
  `update.sh` that finds and pins the latest version.
- A feature also gets a package, `perSystem.packages.<name>` in its own file,
  so `nix run .#<name>` (`nix run github:nothumancode/nixos#<name>` elsewhere)
  runs it without Home Manager, when either holds:
  - Its program is packaged in `pkgs/`: this repo is then the quick way to a
    current build (`modules/home/relate.nix`).
  - This repo's config is the point (settings, plugins, extensions, skills, MCP
    servers), the program can be pointed at that config by a flag or
    environment variable, and building it needs no secret, because CI pushes
    packages to a public cache. Build it like `modules/home/pi.nix`;
    `modules/flake/home-packages.nix` explains the helpers and which modules
    get no package and why.

  Shell setup and services get none. CI caches each package as the check
  `package-<name>`; mention it in `README.md`. When a case is borderline, say
  which condition fails and ask.
- One config, several platforms: x86_64-linux (NixOS-WSL, other Linux) and
  aarch64-darwin (the Macs). A change to `modules/home` reaches all of them, so
  check that every configuration still evaluates:
  `nix flake check --no-build --all-systems` works from any machine. Format with
  `nix fmt .`. Guard platform-specific code with
  `pkgs.stdenv.hostPlatform.isDarwin`/`isLinux` (or `$OSTYPE` in scripts).
- `modules/home/core.nix` (homeManager.core) is the portable part (shells,
  editors, agents, CLI tools); keep anything that needs a secret, a login or a
  background service out of it and in `modules/home/machine.nix`.
- After every successful `rebuild`, run `cache-push`. It uploads the result to
  nixos-rodat.cachix.org, our binary cache, skipping whatever is already there
  or on cache.nixos.org. It needs no sudo, and is part of finishing the change.
- CI (`.github/workflows/build.yml`) also builds every configuration on pushes to
  main and on pull requests, each on a runner of its own system (Ubuntu, macOS),
  and pushes it to nixos-rodat. It takes the list from the flake's `checks`,
  which is generated from `nixosConfigurations`, `darwinConfigurations` and
  `homeConfigurations`, so a new host or machine entry is cached without editing
  CI. Keep it that way: don't hard-code configurations in the workflow.
- Sandboxes (Modal, Vercel) don't switch: they start from the image in
  `hosts/sandbox`, which `.github/workflows/sandbox-image.yml` publishes on
  pushes to main. Change the sandbox through `modules/home/core.nix` or
  `hosts/sandbox`, and test with `nix build .#sandbox-image && ./result | docker load`.
- `modules/binary-caches/_caches.nix` is the only list of binary caches. Add or change
  caches there and nowhere else, and don't run `cachix use`. CI reads it too.
- `templates/` holds the flake templates (README.md, Templates); each project
  template's `AGENTS.md` must keep its shared part identical to the others'
  (check `templates-agents-md`). Test a change with
  `nix flake new /tmp/x -t .#<name>`, then `git init`, `git add -A` and
  `nix flake check` there.
- Skills in `.agents/skills/` (also linked from `.claude/skills/`):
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
  fact where it belongs instead when there is such a place: a comment beside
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
