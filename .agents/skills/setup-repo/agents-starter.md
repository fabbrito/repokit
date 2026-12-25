# <name>

<What it is, in two sentences. What it is not. If private: whether it is written as if public.>

**Write terse.** Fewest words that carry the fact: prose, comments, commits, this file.

## Layout

<Each root and what it owns. A new one when a real boundary asks for it.>

## Who writes what

<Only where the user keeps part of the work, as in a learning repo: what is theirs, and shown as a
snippet, not edited; what is the agent's outright.>

## Build when needed

Nothing before a real need. Ask before deciding what the request, the code or a settled default does
not answer, with a recommendation. What is costly to revert - interfaces, data shapes, external
contracts - is settled before code lands.

Not every finding needs a fix, nor every exception a handler: zoom out, keep what makes the whole
better, say what is left open. That decides what is worth writing; the style guides, how. A guard
over secrets or data keeps its care.

## Style

<With a guide:> `docs/style/<language>.md` binds all code in that language: read it before writing,
hold a review to it. A rule a machine can check becomes a lane instead.

## Knowledge ladder

`code > comments > docs > README`. Write at the lowest rung that holds it. A comment says what the
code cannot: why, what breaks otherwise.

Vocabulary is `GLOSSARY.md`: a glossary and nothing else. One file, until domain terms mix with the
code's; then a file per domain, one for code, and a root `GLOSSARY-MAP.md` that routes. Decisions
that qualify for an ADR go to `docs/decisions.md`, one file.

Name only what a reader can open: this repo, a URL, a package and its version. Never a private repo,
a local path, a `.tmp/` plan or a chat: restate what was learned there.

## Guardrails

- Credentials and data never enter git. Fixtures are made up.
- <With personal data or private documents:> They stay local: never in an issue, a commit, a log
  line or a remote prompt. Ids and counts only. <Each exception, by name.>
- <With datasets or models:> A license travels with what it covers; checked before use.
- What logs in, spends, publishes, reaches a network or runs past 15 minutes is the user's: write
  the code and a `make` target, hand over the line. Installing pinned tools and packages is not.

## The gate

[repokit](https://github.com/fabbrito/repokit)'s templates, copied into `.config/` and owned here;
this repo's own lanes in `lefthook.yml` and the Makefile. `make help` first. Every commit passes
`make check`. A rule a machine can check becomes a lane or a test, not a line here.

<What a green commit has not run: `make test`'s kinds, by hand. If a test can skip, say that skips
still end green: read the count.>

## Commits

`type(scope): subject`, scopes in `.config/commitlint.config.mjs`. AI co-authored: `Co-Authored-By:`
naming the model, never a session link.

## PRs and issues

The body starts from `.github/PULL_REQUEST_TEMPLATE.md` or `.github/ISSUE_TEMPLATE.md`, read first:
`gh` given a body leaves the template out without a word. Each box is ticked by what was run on the
last commit, or has its reason beside it.
