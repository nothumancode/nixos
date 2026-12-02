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

## Memory ledger

`.agents/ledger.md` holds what agents have learned here that the repo doesn't
show. Read it before starting. Keeping it current is part of finishing every
change, like `cache-push`:

- Add an entry when you learn something a later agent would otherwise have to
  rediscover: the cause of a failure that took digging, a decision the user made
  and why, a constraint outside the repo (accounts, Windows, the network), or
  work left open.
- Put a fact where it belongs instead when there is such a place: a comment
  beside the code, `README.md`, or a skill. The ledger is for what has no home.
- Edit, don't append. Update entries that changed; delete ones that are no longer
  true, are done, or now live in code or docs; merge duplicates. Re-date an entry
  when you confirm it again.
- One fact per entry, in one to three lines, starting with the date it was last
  confirmed. Keep the file under about 60 lines by pruning, not by compressing.
- Commit ledger edits with the change they describe. No secrets, tokens or
  personal details such as email addresses.
- Agents with a memory of their own (Claude Code's auto-memory, for one) keep
  facts about this repo here, so every agent sees them.
