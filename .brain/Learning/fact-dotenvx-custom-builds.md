---
type: Learning
confirmed: 2026-12-04
kind: Fact
name: fact-dotenvx-custom-builds
status: superseded
title: dotenvx builds other than default and armor are compiled per request and need DOTENVX_TOKEN; they aren't published
ABOUT:
  - "[[Package/dotenvx]]"
  - "[[Tool/dotenvx]]"
TAGGED:
  - "[[Topic/packaging]]"
  - "[[Topic/secrets]]"
---

install.dotenvx.com serves two prebuilt presets per version: default and armor (catalog.json, also per version at /install/releases/download/v<ver>/catalog.json). Any other set (`dotenvx install --add 1password`, `--add protect --remove telemetry`, or the installer's ?add=...) is compiled on request. Both the CLI and the shell installer stop with "[UNAUTHORIZED] custom builds require authentication. fix: [dotenvx login]" until DOTENVX_TOKEN is set (from `dotenvx token --unmask`; it starts dxo_). The docs leave this out.

The API, as install.sh uses it and pkgs/dotenvx/update.sh now does, all with `Authorization: Bearer $DOTENVX_TOKEN`: POST /api/install/request with form fields os (linux, darwin), arch (uname -m: x86_64, aarch64, arm64), version and build (feature IDs sorted and joined with -), answered by `ins_<32 hex> <archive>`; poll GET /api/install/request/<id> until `completed <archive>` (or failed, canceled, expired); download /api/install/request/<id>/download and download.sha256. A build took about 4 minutes (rc2, 2026-12-04), the three platforms side by side. Asking again for the same os, arch, version and build returns the same request ID, already completed.

The archive stays 404 at the public releases URL and the download is 404 without the token, so pinning needs our own copy. The binary isn't tied to the account (no token, username or request ID in it). The 3.0 binaries are BSD-3-Clause, copyright Scott Motte: the npm platform packages (@dotenvx/dotenvx-linux-x86_64 and others, from dotenvx/forge) ship them with that LICENSE, so copies can be redistributed with it. dotenvx's terms of service restrict copying the hosted Service, not the CLI. Feature IDs include 1 = 1password, p = protect, t = telemetry, n = native (OS keychain), b = bitwarden; armor + 1password + protect without telemetry is 1-a-ar-d-dl-e-f-g-i-k-p-r-s-sd. Without t, no `--internal-events` child is spawned and nothing connects out on local commands.

The 1password feature needs the 1Password CLI (op v2), signed in. For desktop-app unlock, op needs system configuration: nix-darwin programs._1password (copies op to /usr/local/bin, where the app requires it) and, on NixOS, programs._1password (an op wrapper with the setgid onepassword-cli group).
