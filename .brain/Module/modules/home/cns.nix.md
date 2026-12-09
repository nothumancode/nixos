---
type: Module
classes:
  - homeManager
name: modules/home/cns.nix
status: removed 2026-12-09
CONFIGURES:
  - "[[Tool/cns]]"
---

cns (thehumanworks/capnshell) via its upstream HM module; daemon as systemd user service cns.service (launchd agent com.thehumanworks.cns on macOS). Sets the Zscaler CA itself.
