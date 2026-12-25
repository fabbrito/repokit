# repokit — how to work here

Templates in `templates/<t>/` that a repo copies. Commit messages are commitlint's, with one local
rule, `body-bullets`, in `templates/base/commitlint.config.mjs`. The README is the consumer guide —
this file is how to change the thing. The words are `GLOSSARY.md`'s: use them, and add one there
when a term settles.

**Write terse.** Fewest words that carry the fact: prose, comments, commits, this file.

## The invariant

A template is copied, then owned. Nothing ties a copy back here, so a template must stand alone: its
header says where it goes, and it works with only `base` beside it.

Per-repo behaviour is the consumer's own job or a tool's own config (`.shellcheckrc`) — never a
redefined template job: an extended job wins over a local one with the same name.

Built-in commitlint rules first. A local rule only for what none can express — today, the bullet
body.

This repo is its own first consumer, without copies: `lefthook.yml` extends `templates/`, the
Makefile includes `templates/base/make.mk`, `.config/` and `docs/style/shell.md` are symlinks into
`templates/`. Never replace a symlink with a copy. `.config/commitlint.config.mjs` imports `base`'s
in place: every commit here goes through the rule it ships.

## Errors are the product

- Every `body-bullets` rejection says what is wrong **and what to write instead**. Only the first
  half is an unfinished feature. Built-in rules say only the first; `helpUrl` covers the rest.
- Every rule is an error or off: the hook runs `--strict`, which fails a warning.
- Aggregate: grade the whole message. One pass, everything to fix.

## Templates

- Every `lefthook.yml` holds git hooks only: `pre-commit` over the staged set, formatters write +
  `stage_fixed`, linters check. The whole tree is the template's `make.mk`: `check::` read only,
  `fmt::` writes, never stages. A lane goes in both; `tests/templates.bats` refuses a `check`/`fix`
  lefthook hook.
- A job handed paths carries `file_types: [not symlink]`. A whole-tree formatter checks on commit,
  never writes.
- Every tool a template runs is pinned in its `mise.toml`, or by the language's own pin
  (`rust-toolchain.toml`, `bun.lock`, `uv.lock`). No fallback to a system copy.
- Runtimes (node, bun, uv, python, rust) are the machine's, never a template pin: global mise or
  rustup locally, a setup step in CI.

## Shell

- `docs/style/shell.md` binds every script, test and recipe here: read it before writing shell, hold
  a review to it. It is the `shell` template's, symlinked: a rule changed there ships.
- bash 4.4+.
- A regex with a bracket class goes in a variable: inline, `[[:space:]]` reads as the closing `]]`
  to more than one parser, `shfmt` included.

## Tests

- Test our code and our composition, not lefthook's or mise's mechanics.
- bats, with bats-support and bats-assert: what the tool gives first - `run -N`, `assert_output`,
  `bats_test_function` - before a helper of our own.
- Every `body-bullets` case gets a `.msg` + `.expect` in `tests/commit-msg/`: one test each.
  `tests/<template>.bats` copies a template into a throwaway repo and commits through it; every
  template gets `tests/templates.bats`' structural checks. Their tools' own behaviour is theirs to
  test.
- `make test`, never bare `bats`: make puts mise's pinned tools on `PATH` and the helpers on
  `BATS_LIB_PATH`. `make test ARGS='-f upgrade'` runs a subset. GNU parallel, if the machine has it,
  runs them in parallel: speed only, so no pin.

## Commits

- Every commit lands green: lefthook's `pre-commit` runs the templates over the staged set. `make
  check` runs the same tools over the whole tree. Never bare `lefthook run` — `make` or `mise
  exec --`.
- `type(scope): subject`, scope from `.config/commitlint.config.mjs`. The hook owns the shape — do
  not restate it here.
- AI co-authored: `Co-Authored-By:` naming the model. Never a session link.
- Commits, PRs, comments and docs name only what lives in this repo. No consumer repo, path on disk
  or outside commit: say what changed and why, not where the idea came from.

## Scope

Omissions are deliberate and listed under **Not here** in the README. Bring the trigger, not the
feature.

The goal is templates that work and stay easy to follow, not every finding fixed or every exception
handled. Before a fix, zoom out: does it happen in practice, what does it cost when it does, is the
whole better with the fix in it? Leaving a rare case open is an answer: say so in the review. When
fixes need fixes, look again: the answer may be to remove something.

This decides what is worth writing; the style guides, how. What is written keeps their rules, and a
guard over secrets or data keeps its care.
