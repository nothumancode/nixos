# Notes for coding agents

NixOS and Home Manager config; `README.md` describes the layout. `CLAUDE.md` links
here.

- Apply changes with `rebuild` (`nh os switch` on NixOS, `nh home switch`
  elsewhere). Flakes only see files git tracks, so `git add -N` new files first.
- After every successful `rebuild`, run `cache-push`. It uploads the result to
  nixos-rodat.cachix.org, our binary cache, skipping whatever is already there
  or on cache.nixos.org. It needs no sudo, and is part of finishing the change.
- CI (`.github/workflows/build.yml`) also builds every configuration on pushes to
  main and on pull requests, and pushes it to nixos-rodat. It takes the list from
  the flake's `checks`, which is generated from `nixosConfigurations` and
  `homeConfigurations`, so a new host or machine entry is cached without editing
  CI. Keep it that way: don't hard-code configurations in the workflow.
- `modules/binary-caches.nix` is the only list of binary caches. Add or change
  caches there and nowhere else, and don't run `cachix use`. CI reads it too.
- Skills in `.agents/skills/` (also linked from `.claude/skills/`):
  `machine-setup` sets up, checks or repairs a machine, and `sops-secrets`
  covers secrets.
