---
type: Command
command: GHE_NPM_TOKEN="$(fnox get GHE_NPM_TOKEN)" npm install
name: fnox-get-scoped
FOR:
  - "[[Secret/GHE_NPM_TOKEN]]"
  - "[[Tool/fnox]]"
---

Pass a non-exported secret only to the command that needs it.
