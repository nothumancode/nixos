---
name: knowledge
description: Read and record what agents have learned about this repo in .brain, its knowledge graph (a Relate markdown vault, one note per node). Use at the start of work here (brain brief), before changing a module, tool, host, workflow or secret (read what is known about it), when asked what is known, open or decided and why, and at the end of a change to record a gotcha, decision, preference, convention or open item. Also use it when a brain command fails.
---

# Knowledge graph

`.brain/` holds what agents learned here that the repo doesn't show, as a
graph: learnings linked to the modules, tools, hosts, workflows, secrets and
sessions they concern. It is a [Relate](https://relatedb.ai) markdown vault:
each node is a note, `.brain/<Label>/<name>.md`, with its properties in YAML
frontmatter, its relationships as lists of `[[Label/name]]` links, and its
`body` property as the text. Git tracks the notes and `.brain/ontology.yaml`,
so they diff and review like code. The ontology is the model: every label, its
properties, and its relationships in the descriptions.

Every call goes through `scripts/brain`, called `brain` below (from the repo
root, `.agents/skills/knowledge/scripts/brain`). It passes its arguments to
`relate` with the store and the flags it needs, and retries while another agent
has the store open. relate's own skill covers Cypher and the CLI.

## Read

- `brain brief` prints conventions and preferences in full, the open items,
  and an index of every decision, gotcha and fact with what each is about.
  Read it before working here.
- One note: `cat .brain/Learning/got-fnox-glob.md`. Search: `rg -i zscaler .brain`.
- What is known about something:

  ```sh
  brain --read-only "MATCH (l:Learning)-[:ABOUT]->(x {name: 'modules/home/tmux/default.nix'})
    RETURN l.kind, l.name, l.title, l.body"
  ```

- By topic: `MATCH (l:Learning)-[:TAGGED]->(:Topic {name: 'tls'}) RETURN l.title, l.body`.
  The topics: `MATCH (t:Topic) RETURN t.name`.
- Why something is the way it is: `MATCH (s:Session)-[:PRODUCED]->(l:Learning
  {name: 'dec-keep-neovim'}) RETURN s.date, s.request, s.body`.

Pass `--read-only` for reads. Output is TOON for agents; add `--json` to parse it.

## Record

Record what a later agent would otherwise have to rediscover: the cause of a
failure that took digging, a decision the user made and why, a constraint
outside the repo (accounts, Windows, the network), or work left open. Not what
the code, a comment, README.md or a skill says or should say: put it there
instead. Record as part of the change, and commit `.brain` with it.

A learning has:

- `name`: a slug starting with its kind (`conv-`, `pref-`, `dec-`, `got-`,
  `fact-`, `open-`). It is the file name; never rename it.
- `kind`, `title` (the fact in one line), `body` (the fact, its cause or
  reason, and what to do, in one to three short paragraphs), `confirmed`
  (today), `status` (`current`, or `open` for an Open item).
- Links: `about`, the entities it concerns as `Label/name`, as in the notes'
  links (create a missing entity first); `topics`, from the existing ones
  where they fit.

Record the session once, first, so the learnings can link to it. pi has the id
in `$PI_SESSION_ID`; use its first 8 characters, or else
`<date>-<agent>-<topic>`. Fill in `body`, the outcome, at the end:

```sh
brain --fetch-params p=/dev/stdin '
MERGE (s:Session {name: $p.name})
SET s.agent = $p.agent, s.started = $p.started, s.date = left($p.started, 10),
    s.request = $p.request, s.body = $p.body
RETURN s.name' <<'EOF'
{"name": "01a23d61", "agent": "pi", "started": "2026-12-03T19:29",
 "request": "What the user asked for.", "body": "What came of it."}
EOF
```

Add or update a learning. `MERGE` on the name makes the same call an update:

```sh
brain --fetch-params p=/dev/stdin '
MERGE (l:Learning {name: $p.name})
SET l.kind = $p.kind, l.title = $p.title, l.body = $p.body, l.confirmed = $p.confirmed,
    l.status = CASE $p.kind WHEN "Open" THEN "open" ELSE "current" END
WITH l
CALL (l) {
  UNWIND $p.about AS link
  WITH l, split(link, "/")[0] AS label, substring(link, size(split(link, "/")[0]) + 1) AS key
  MATCH (x {name: key}) WHERE label IN labels(x)
  MERGE (l)-[:ABOUT]->(x)
}
CALL (l) { UNWIND $p.topics AS t MERGE (x:Topic {name: t}) MERGE (l)-[:TAGGED]->(x) }
CALL (l) { MATCH (s:Session {name: $p.session}) MERGE (s)-[:PRODUCED]->(l) }
RETURN l.name, [(l)-[:ABOUT]->(x) | x.name] AS about, [(l)-[:TAGGED]->(t) | t.name] AS topics' <<'EOF'
{"name": "got-example", "kind": "Gotcha", "title": "The fact in one line.",
 "body": "What happens, why, and what to do.", "confirmed": "2026-12-04",
 "about": ["Tool/fnox", "Module/modules/home/fnox.nix"], "topics": ["secrets"],
 "session": "01a23d61"}
EOF
```

Check that `about` in the result lists every link you passed: a missing target
is skipped without an error. Add `(l)-[:RECORDED_IN]->(:Document)` when the
fact is also written down somewhere, and `(s)-[:WORKED_ON]->(x)` for what the
session changed.

A new entity is a `MERGE` on its label and name, linked as the ontology
describes: `MERGE (t:Tool {name: 'mcpfs'}) SET t.title = 'mcpfs', t.kind =
'cli', t.body = 'One line on what it is.'`, then for example `(m:Module)-[:CONFIGURES]->(t)`.

## Keep it true

- Edit, don't add: look for the fact first (`brain brief`, `rg`) and update
  that learning; merge duplicates (move their links, delete one).
- Re-date `confirmed` when you confirm a fact again.
- A fact replaced by a newer one: set the old one's `status` to `superseded`
  and link `(new)-[:SUPERSEDES]->(old)`. A fact that was wrong: fix or delete it.
- An Open item that is done: delete it (`MATCH (l:Learning {name: $n}) DETACH
  DELETE l`), or turn the outcome into a Decision or Fact if it is worth
  knowing.
- An entity's properties (a Module's `status`, a Host's `status`) are facts
  too: update them when you change what they describe.
- No secrets, tokens or personal details such as email addresses. Secret
  nodes hold names and where the values live, never values.

## What the vault needs (relate 1.5.0)

- One process at a time may have it open for writing. Never leave relate
  running on `.brain` (`relate serve`, its MCP server, the interactive shell):
  everyone else gets exit 5 until it closes. `brain` retries for 10 s.
- Every node has a unique `name`, which is its file name. relate names a note
  after `name`, else `title`, else the alphabetically first property, whatever
  key `ontology.yaml` declares, and when that isn't the declared key the next
  open refuses the whole vault. So always set `name`, keep it safe in a path
  (`/` makes subfolders, case doesn't distinguish), and never rename it.
- One label per node: a second label moves the note to another folder. A
  learning's kind is its `kind` property.
- No properties on relationships, and no relationship types declared in
  `ontology.yaml`: relate enforces a declared type's single from and to label.
- Delete with Cypher (`DETACH DELETE`), not by deleting the file: a note that
  others link to comes back as an empty stub.
- Editing notes by hand is fine while no relate process has the store open.
  Afterwards run `brain "RETURN 1"`: it reads the notes, validates them and
  rewrites them in canonical form.
- A write that fails with "final checkpoint failed" (exit 1) is already
  committed to the log: fix the node rather than repeat the write.
- `--param` reads a value as JSON first, so dates and versions (`2026-12-04`,
  `1.5.0`) fail; pass values as JSON on stdin with `--fetch-params p=/dev/stdin`,
  as above.
- Git ignores `.brain/.relate/` (engine state; `brain` rebuilds it from the
  notes in a fresh checkout), the `.relate.lock` and `.relate.writer` markers,
  and the `index.md` and `log.md` views relate regenerates.
