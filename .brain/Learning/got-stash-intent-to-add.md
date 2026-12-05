---
type: Learning
confirmed: 2026-12-05
kind: Gotcha
name: got-stash-intent-to-add
status: current
title: git stash fails while a file is only added with git add -N
ABOUT:
  - "[[Command/git-add-n]]"
  - "[[Tool/git]]"
TAGGED:
  - "[[Topic/git]]"
---

The convention to `git add -N` new files before a build leaves intent-to-add entries, and `git stash` refuses them: "error: Entry '<file>' not uptodate. Cannot merge." Before stashing (for example to pull), run `git add <file>` on those files, or `git rm --cached <file>` and stash with `-u`; or commit them.
