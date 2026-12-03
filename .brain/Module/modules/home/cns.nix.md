---
type: Module
classes:
  - homeManager
feature: cns
name: modules/home/cns.nix
status: committed
CONFIGURES:
  - "[[Tool/cns]]"
---

cns (thehumanworks/capnshell) via its upstream HM module; daemon as systemd user service cns.service (launchd agent com.thehumanworks.cns on macOS). Sets the Zscaler CA itself.
