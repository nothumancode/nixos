---
type: Learning
confirmed: 2026-12-08
kind: Decision
name: dec-audit-defaults
status: current
title: |-
  Opinionated defaults from the 2026-12-08 audit: weekly nh clean, no generated manuals, slim yazi, rebase-on-pull git
ABOUT:
  - "[[Module/modules/home/gh.nix]]"
  - "[[Module/modules/nh.nix]]"
  - "[[Module/modules/nix.nix]]"
  - "[[Profile/homeManager.core]]"
  - "[[Profile/nixos.base]]"
  - "[[Tool/git]]"
  - "[[Tool/nh]]"
TAGGED:
  - "[[Topic/performance]]"
---

The user asked for an opinionated audit and left the choices to the agent. nh clean runs weekly on every machine (--keep 5 --keep-since 14d --no-gcroots --optimise): --no-gcroots because nh would otherwise delete old GC roots, among them the lazy installs in ~/.local/state/lazy and direnv's dev shells. documentation.nixos.enable and Home Manager's manual.manpages.enable are off: both render every option of every module on each switch, which cost evaluation time and memory on the 11 GiB WSL VM. yazi drops nixpkgs' optional preview tools (ffmpeg, ImageMagick, poppler, 7-Zip: ~450 MB, sandbox image included).

git: pull.rebase with rebase.autoStash and updateRefs, push.autoSetupRemote (agents push new branches without -u), fetch.prune, histogram diffs, zdiff3 conflicts, rerere. warn-dirty is off because agents keep ~/nixos dirty. Revert any of these in its module if the user objects.
