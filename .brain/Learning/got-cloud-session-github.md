---
type: Learning
confirmed: 2026-12-05
kind: Gotcha
name: got-cloud-session-github
status: current
title: |-
  Claude Code cloud sessions can't download GitHub tarballs, so github: flake inputs fail there
ABOUT:
  - "[[Tool/claude-code]]"
  - "[[Tool/nix]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/networking]]"
  - "[[Topic/tls]]"
---

In a Claude Code cloud session (claude.ai/code), the agent proxy answers 403 to GitHub archive downloads and the GitHub API, so locking or fetching a github: input fails; git over HTTPS works. Workarounds: fetch the locked revision with git and `nix store add` it (the NAR hash matches the lock), or lock with `--override-input <input> git+https://github.com/<owner>/<repo>?shallow=1`. builtins.fetchTree inside an input (llm-agents does this for autolith and crane) ignores both, so evaluating this whole repo there needs a patched local llm-agents. Fixed-output fetchgit builds also fail TLS on the proxy CA; prebuild the output path instead.

None of this happens on the machines or in GitHub Actions: there, verify what the cloud session could not build (macOS, network-heavy fetches) through CI.
