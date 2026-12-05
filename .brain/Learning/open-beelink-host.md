---
type: Learning
confirmed: 2026-12-05
kind: Open
name: open-beelink-host
status: open
title: The Beelink's config is ported into hosts/beelink but never switched, and the port is incomplete
ABOUT:
  - "[[Host/beelink]]"
  - "[[Module/modules/user.nix]]"
TAGGED:
  - "[[Topic/workflow]]"
---

On 2026-12-05 the Beelink's unpushed #nixos was folded into hosts/beelink (hardware file, boot loader, hostname nixos, tomas's groups and linger, rodat's second account, locale, networking, Tailscale, sleep, audio, keyring, gpg-agent, Hyprland, build limits, stateVersion), with its Rex server and the rex-http LAN bridge on port 7297, and wget (now in homeManager.core). Still to do: decide the gaps below, then `nh os build`, `nh os switch "$HOME/nixos#beelink"` and cache-push. The machine still runs ~/.config/nixos (not a git repo; /etc/nixos points to it), which also has a Home Manager desktop and SOPS (secrets move to fnox: dec-beelink-into-repo).

In the old system but not in hosts/beelink: Rex's own Tailscale node (rex-nixos; its auth key is the SOPS secret tailscale_authkey), ca-derivations, memory.nix tuning (zram zstd 50%, swappiness, nix-daemon CPUQuota 200% and MemoryMax 8G, tailscaled OOM protection), consoleblank=0, extra fonts, and the other Home Manager modules of the old config. Left out on purpose: vim (Neovim covers it), and the speak and brain packages. The user wants the rodat account kept (rodat is also their user on WSL). `nh os test` is no dry run: Home Manager moves the dotfiles it replaces to *.hm-backup. Delete this item once the Beelink runs #beelink.
