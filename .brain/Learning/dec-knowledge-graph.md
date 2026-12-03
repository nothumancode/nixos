---
type: Learning
confirmed: 2026-12-03
kind: Decision
name: dec-knowledge-graph
status: current
title: Agent knowledge moved from .agents/ledger.md to the .brain Relate vault
ABOUT:
  - "[[Document/ledger]]"
  - "[[Module/modules/home/relate.nix]]"
  - "[[Tool/relate]]"
RECORDED_IN:
  - "[[Document/knowledge-skill]]"
TAGGED:
  - "[[Topic/agents]]"
  - "[[Topic/workflow]]"
---

The user asked for the move; the agent weighed it and decided (2026-12-03). For: links between learnings and the modules, tools, hosts and sessions they concern; queries such as everything about fnox or every open item; no 60-line budget forcing facts out; one file per fact, so parallel agents and branches conflict far less than on one ledger file; still plain markdown that diffs, reviews and reads without relate. Against, and how each is handled: one writer per store (one-shot CLI calls through `brain`, no long-running MCP server); relate is young and its vault writer ignores the ontology key (every node keyed by `name`); writing Cypher costs more than editing a line (the skill's recipes); agents must run a command first (`brain brief`, required by AGENTS.md); relate in every profile (70 MiB, also in sandboxes). The ledger's entries were migrated; it was deleted.
