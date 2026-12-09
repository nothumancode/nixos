---
type: Learning
confirmed: 2026-12-09
kind: Open
name: open-beelink-host
status: open
title: The Beelink's config is ported into hosts/beelink but never switched, and the port is incomplete
ABOUT:
  - "[[Host/beelink]]"
  - "[[Module/modules/common.nix]]"
  - "[[Tool/atuin]]"
TAGGED:
  - "[[Topic/workflow]]"
---

On 2026-12-05 the Beelink's unpushed #nixos was folded into hosts/beelink (hardware file, boot loader, hostname nixos, tomas's groups and linger, rodat's second account, locale, networking, Tailscale, sleep, audio, keyring, gpg-agent, Hyprland, build limits, stateVersion). Its Rex server and rex-http LAN bridge went with Rex on 2026-12-09 (dec-minimal-home), and its tools with the trim. Still to do: decide the gaps below, then `nh os build` and `nh os switch "$HOME/nixos#beelink"`. The machine still runs ~/.config/nixos (not a git repo; /etc/nixos points to it), which also has a Home Manager desktop and SOPS (secrets move to Doppler: dec-beelink-into-repo).

Undecided, asked 2026-12-05: the brain conversation index (CLI and user service), the rclone mount (its config came from SOPS). atuin is decided: every machine has it since 2026-12-09 (modules/home/atuin.nix); the Beelink's existing history comes in with `atuin import auto`, or through sync after `atuin login`. Also not ported yet: the Home Manager desktop (Hyprland's terminal, bar, notifications and their fonts), memory.nix tuning (zram zstd 50%, swappiness, nix-daemon CPUQuota 200% and MemoryMax 8G, tailscaled OOM protection), consoleblank=0. The user wants the rodat account kept (rodat is also their user on WSL). `nh os test` is no dry run: Home Manager moves the dotfiles it replaces to *.hm-backup. Delete this item once the Beelink runs #beelink.
