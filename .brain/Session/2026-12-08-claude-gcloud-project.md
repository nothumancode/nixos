---
type: Session
agent: claude
date: 2026-12-08
name: 2026-12-08-claude-gcloud-project
request: Always use default-rodat as the gcloud application default project and quota project.
started: 2026-12-08T00:00
PRODUCED:
  - "[[Learning/fact-gcloud]]"
---

modules/home/machine.nix sets CLOUDSDK_CORE_PROJECT, GOOGLE_CLOUD_PROJECT and GOOGLE_CLOUD_QUOTA_PROJECT to default-rodat; reasons in config-notes; machine-setup steps updated. Switched rodat and ran cache-push.
