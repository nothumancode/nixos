---
type: Learning
confirmed: 2026-12-06
kind: Decision
name: dec-agent-browser
status: superseded
title: agent-browser is in homeManager.core with Obscura (pkgs/obscura, upstream's release) as default engine; engines lazy; private network stays blocked
ABOUT:
  - "[[Module/modules/home/agent-browser.nix]]"
  - "[[Package/obscura]]"
  - "[[Profile/homeManager.core]]"
  - "[[Tool/agent-browser]]"
  - "[[Tool/obscura]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/packaging]]"
---

The user asked (2026-12-06) for agent-browser with Obscura as the default runtime, integrated in this config and usable alone, with defaults that suit them and agents. It went into homeManager.core rather than starting isolated (pref-isolated-first) because the user asked for it integrated. Obscura (~157 MB) and, on Linux, Chromium (~1.8 GB, the Chrome fallback) are lazy (pref-lazy-install); the wrapper installs the requested engine before agent-browser starts it, because agent-browser gives Obscura 10 s and a first download took 12 s.

Obscura is pkgs/obscura, upstream's -stealth release binaries (render+stealth, as nixpkgs builds it), not nixpkgs' 0.2.2: 0.2.8 names links in snapshots and 0.2.7 fixed iframes. The user chose this (2026-12-06) after checking that nobody publishes a current build worth depending on: nixhub/devbox had 0.2.2 only, FlakeHub nothing, the nixpkgs update PR (#577144, to 0.2.5) stalled, and on GitHub only personal config repos had 0.2.8 (jpetrucciani/nix, a monorepo with ~15 inputs and no stealth build). Move back to nixpkgs once it catches up.

Defaults are environment variables (they outrank agent-browser's config files): engine obscura, content boundaries on, max output 50000. OBSCURA_ALLOW_PRIVATE_NETWORK stays off (upstream's SSRF protection), so localhost pages need it per session or Chrome; the skill says so. agent-browser applies an engine from env or config on every command, so Chrome needs AGENT_BROWSER_ENGINE=chrome on every command of that session.

The skill goes in ~/.agents/skills (pi and Codex read this shared Agent Skills directory) and ~/.claude/skills, only when programs.agent-browser.enableSkillsIntegration is on: the user asked for that option (2026-12-06), off by default so importing the module from this flake installs no skill, and on in homeManager.core. Not also in ~/.codex/skills or ~/.pi/agent/skills: pi warns about two skills with one name and keeps the first. relate's skill still goes per agent (modules/home/relate.nix).
