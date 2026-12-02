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
  not). User services that need the Zscaler CA set it themselves, as
  `claude-wif.nix` and `cns.nix` do.
- 2026-12-02 · Fetcher TLS behind Zscaler: `NIX_GIT_SSL_CAINFO` looks like the fix
  but does nothing (nix-prefetch-git doesn't export `GIT_SSL_CAINFO`). The working
  fix is in `modules/zscaler/nixos.nix`; if fetchers fail TLS again, check
  `systemctl show nix-daemon -p Environment`.
- 2026-12-02 · Cachix's API reports `permission: Read` for the owner's personal
  token on nixos-rodat, yet pushes work. Not a reason to replace the token.

## Decisions

- 2026-12-02 · The config lives in `~/nixos`, owned by the user, so edits need no
  sudo. `/etc/nixos.bak` is the copy from before the move; there's deliberately no
  `/etc/nixos` symlink.
- 2026-12-02 · Never put Anthropic federation variables in global Claude settings
  or session variables: plain `claude` must stay on the claude.ai subscription.

## Open

- Whether `cache-push` should run by itself after `rebuild`. For now agents run it,
  and CI pushes every configuration on each push to main.
