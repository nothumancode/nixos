---
type: Learning
confirmed: 2026-12-08
kind: Fact
name: fact-gcloud
status: current
title: "gcloud project and ADC: default-rodat, set by the config"
ABOUT:
  - "[[Module/modules/home/machine.nix]]"
  - "[[Tool/fnox]]"
  - "[[Tool/gcloud]]"
RECORDED_IN:
  - "[[Document/skill-machine-setup]]"
TAGGED:
  - "[[Topic/secrets]]"
---

Account with access to project default-rodat; fnox's GCP KMS provider uses Application Default Credentials (gcloud auth application-default login). Not needed to rebuild or to decrypt with a matching age identity.

The user wants default-rodat as gcloud's project and as the ADC project and quota project at all times (2026-12-08), so modules/home/machine.nix sets CLOUDSDK_CORE_PROJECT, GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_QUOTA_PROJECT (reasons in config-notes). Shells opened before the switch lack them. A project needing another GCP project overrides them in its .envrc.
