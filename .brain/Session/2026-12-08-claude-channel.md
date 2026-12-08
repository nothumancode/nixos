---
type: Session
agent: claude
date: 2026-12-08
name: 2026-12-08-claude-channel
request: |-
  An easier way to start Claude Code with development channels (claude --dangerously-load-development-channels server:webhook): an env var in claude.nix if one exists, otherwise a wrapper.
started: 2026-12-08T11:40
WORKED_ON:
  - "[[Module/modules/home/claude.nix]]"
---

No env var or setting exists for it in Claude Code 2.1.339 (checked the binary; channelsEnabled only allows channels). Added the claude-channel wrapper to modules/home/claude.nix: claude-channel webhook [claude options] [-- prompt]. Reasons in config-notes; README mentions it. Checked that it shows Claude's dev-channels dialog with Channels: server:webhook. Switched rodat and ran cache-push.
