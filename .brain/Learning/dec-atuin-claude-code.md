---
type: Learning
confirmed: 2026-12-10
kind: Decision
name: dec-atuin-claude-code
status: current
title: |-
  atuin's full setup for Claude Code and pi, declared in Home Manager: daemon, threads, command hooks and the MCP server
ABOUT:
  - "[[Module/modules/home/atuin.nix]]"
  - "[[Module/modules/home/claude-code.nix]]"
  - "[[Tool/atuin]]"
  - "[[Tool/claude-code]]"
  - "[[Tool/pi]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/terminal]]"
---

Asked whether search should show both shells' history, the user answered (2026-12-10): "Yes and I'll also login to the cloud and I want claude code to get the atuin setup in full including hooks and the MCP server". The user runs `atuin login` themselves.

Chosen by the agent: do declaratively what `atuin setup` writes (it edits files Home Manager owns or merges, so it must not be run); the daemon as Home Manager's service (systemd socket on Linux, launchd on macOS) instead of atuin's autostart; Claude Code through Home Manager's programs.claude-code with mutableSettings, so ~/.claude/settings.json stays writable and the hooks merge in; the MCP server through that module's plugin (tools named mcp__plugin_hm_atuin__*). Claude Code only: pi wasn't asked for, and `atuin setup` would also write pi's extension and MCP config. Output capture (pty proxy) stays off. Once logged in, threads sync with tool calls and results, minus the secrets atuin recognises, end-to-end encrypted.

Tested in a cloud session on 2026-12-10 with the generated files: hook payloads were recorded with author claude-code, exit code and duration; the daemon captured a Claude Code transcript as a thread; `claude mcp list` showed plugin:hm:atuin, and its history and thread tools answered. Not tested: a switch on a real machine, the Macs, Zscaler for sync.

Then the user asked: "Connect pi" (2026-12-10). pi gets two extensions in ~/.pi/agent/extensions: the one `atuin hook install pi` writes (generated at build time, with atuin's store path), which records pi's bash commands with author pi, and one that registers the MCP server with pi.registerMcpServer. ~/.pi/agent/mcp.json stays pi's own, because pi edits it (`pi mcp add`, /mcp). Tested in a cloud session against a fake OpenAI-compatible model: the command was recorded (also without ATUIN_SESSION), the daemon captured the pi session as a thread, and a codemode script called mcp__atuin__atuin_history and got the command back.
