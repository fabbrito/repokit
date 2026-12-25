<!-- Title becomes the merge commit's body: type(scope): subject — lowercase, no trailing period,
<= 72 chars. The types and scopes are the gate's, in .config/commitlint.config.mjs.

Write terse throughout — sacrifice grammar for concision, and cut every word the diff already
says. A section with nothing to add is deleted, not filled.

A paragraph or a bullet is one line, however long: GitHub shows a line break here as one.

Start from the problem, not from the code. A name, a code or an example the reader has not met is
explained where it first appears, or left out.

Name only what lives in git. A session link, review round, chat, or local or `.tmp/` file is
leakage into permanent shared history, and its reader cannot open it. -->

## What

<!-- What changed for a caller. The diff says how. -->

## Why

<!-- What made it necessary: the problem, or the decision it enacts. Not what, not how. -->

## Notes

<!--
Only what the diff cannot say: a gotcha found, something deliberately not done.

Trailers go last, in the commit. AI co-authorship names the model.
-->

## Checks

<!-- Ticked by what was run on the last commit; one left open says why. -->

- [ ] `make test`: every test passed, none skipped
