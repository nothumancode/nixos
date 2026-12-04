---
type: Learning
confirmed: 2026-12-04
kind: Open
name: open-beelink-host
status: open
title: The Beelink's running config still has to be ported into hosts/beelink, on the Beelink
ABOUT:
  - "[[Host/beelink]]"
  - "[[Module/modules/user.nix]]"
TAGGED:
  - "[[Topic/workflow]]"
---

The Beelink isn't reachable from the WSL machine (not a cns peer, not on its network), so the port happens on the Beelink, on branch `beelink` (its pull request): copy /etc/nixos/hardware-configuration.nix to hosts/beelink/_hardware.nix, drop the pathExists guard, and carry everything else the running system has into hosts/beelink/default.nix (boot loader, hostname, desktop, networking, locale, tomas's other groups, system.stateVersion), or the switch removes it. No sops-nix: set each old SOPS secret with `fnox set NAME` (dec-beelink-into-repo).

The Beelink's agent had built an unpushed #nixos with tomas on 2026-12-04; fold what it has into hosts/beelink rather than keep a second host or its own per-user plumbing. `nh os test` also activates Home Manager for tomas, so it is no dry run. Home Manager moves the dotfiles it manages (~/.ssh/config, ~/.bashrc, ~/.config/nvim, ~/.config/git/config and so on) to *.hm-backup. Delete this item once the Beelink runs #beelink.
