---
type: Learning
confirmed: 2026-12-09
kind: Decision
name: dec-uv-no-python-downloads
status: current
title: |-
  uv never downloads a Python: its builds can't start on NixOS, so Python always comes from Nix
ABOUT:
  - "[[Module/modules/home/core.nix]]"
  - "[[Tool/uv]]"
TAGGED:
  - "[[Topic/packaging]]"
---

The user asked (2026-12-08) whether uv should be kept from managing its own Python. Tested on rodat: `uv python install 3.13` downloads a python-build-standalone build for generic Linux, which fails with "Could not start dynamically linked executable" (no nix-ld here, and none in the sandbox image); uv then prefers that broken install and warns on every run, and it leaves a python3.13 link in ~/.local/bin. So modules/home/core.nix enables programs.uv with settings.python-downloads = "never" (~/.config/uv/uv.toml, read by every uv process, unlike a session variable). uv uses the Python on PATH (core's python3, or a dev shell's); asked for a version that isn't there, it says downloads are off. Another version comes from Nix: the uv template takes any CPython from nixpkgs-python. It applies on the Macs too, where downloads would run, so every machine behaves the same; that part is the agent's choice and unverified on a Mac. Since 2026-12-09 no uv is on PATH (dec-minimal-home), so ~/.config/uv/uv.toml is gone; the uv template's dev shell sets UV_PYTHON_DOWNLOADS=never instead, and a project's own uv needs the same.
