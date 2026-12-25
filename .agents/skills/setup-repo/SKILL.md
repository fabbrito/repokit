---
name: setup-repo
description: Set up a new repo from these templates. Use when the user wants to start a new repo or project.
argument-hint: "[name or path, and what it is for]"
---

# Set up a new repo

The session runs in repokit; the work lands in the **target**, another folder. repokit is read, not
written: its `AGENTS.md` and `GLOSSARY.md` are its own, never the target's. Name the target's path
in every write, and use `git -C <target>` and `make -C <target>`.

**A conversation, not a script.** Whatever the brief, the target or the machine does not settle is
the user's: ask when it comes up, in any step, with a recommendation from what you have seen. Two
things are fixed: the `base` template, and the lane that refuses credentials.

**Something missing** - a skill, mise, a runtime - is a question too: say what it is for, where it
comes from and the exact command, and run it on a yes. A skill: installed globally, or in the target
alone? Declined, ask its questions yourself. Without mise, stop: nothing below runs.

`grilling` and `domain-modeling` are [mattpocock/skills](https://github.com/mattpocock/skills)'.

## 1. Ground

Read what the user gives: a brief, reference files. Then call the `grilling` skill on what shapes
the first commit:

- what the repo is for, and what it is not;
- its name and path;
- the stack, so which templates;
- the boundaries it starts with: one package until a second is real;
- private or public, and the license;
- who writes what: in a learning repo the user may keep the solutions, and the agent the rest;
- what must stay out of git, a remote prompt or a log: data, documents, personal data.

A domain question that comes up is noted for step 5, not opened.

Done when no answer left would change the first commit.

## 2. Tooling

The path holds a repo already: stop and say so, this skill starts new ones. Else `git init` it.

Copy `base`, then the stack's templates: this repo's README, **Use it**, says where each file goes.
Then the target's own part:

- **Commit scopes**, in `.config/commitlint.config.mjs`: `dirs()` over the roots it has.
- **Makefile**: a `help` target, as in repokit's own; no template brings one. A make target that
  needs `.env` sources it as [local-lanes.md](local-lanes.md) shows.
- **`deps::`**: the stack's own install, `mise exec -- uv sync --locked` say; `--all-packages` when
  a uv workspace's root is no package.
- **Lanes of its own**, from [local-lanes.md](local-lanes.md): always the one that refuses
  credentials and data; the others when there are unit tests, or a stack sits in a subfolder or has
  no template.
- **Tests**: `make test` runs every kind. Kinds are named for what they are (unit, integration,
  e2e). Only unit ones may join the gate, in the hook and in `check::` both.
- **`.gitignore`**: `.tmp/`, `lefthook-local.yml`, `.env` and `.env.*` but `!.env.example`, data,
  the stack's caches.
- **`.github/`**, if wanted: repokit's own `PULL_REQUEST_TEMPLATE.md` and `ISSUE_TEMPLATE.md`,
  adapted: what must never appear there, what "done" is observed by, and a **Checks** box per thing
  the hook does not run.
- **`LICENSE`**, as settled.
- **Public**: the `actions` template too. The commands in its `REPOSITORY.md` are the user's to run.

Done when `make -C <target> deps hooks`, then `fmt check`, end green.

## 3. Docs

The first commit always has two:

- **`README.md`**: what it is, how to start.
- **`AGENTS.md`**, with `CLAUDE.md` a symlink to it: how an agent works there, as a CONTRIBUTING
  would say it. Commands are `make help`'s, facts are the docs'. Start from
  [agents-starter.md](agents-starter.md): every line made true of the target, or cut. Its opinions
  are proposals: show the draft and ask what to cut. The gate and the commits stay, the hooks
  enforce them.

The rest are proposed when their trigger comes. One the brief already met goes in the first commit:

- **`GLOSSARY.md`**, at the first term settled.
- **`docs/DESIGN.md`**, when what it is meant to be, and promises, is settled.
- **`docs/style/<language>.md`**, at the first rule no linter can hold. `shell`'s template brings
  its own.
- **`docs/roadmap.md`**, when the order of work is settled.
- **`docs/decisions.md`**, at the first choice costly to undo that would puzzle a reader: one file,
  in place of an ADR each.
- **`docs/index.md`**, when a reader must ask which doc answers what: it routes, and repeats none.

Done when the user has settled the draft of `AGENTS.md`.

## 4. First commit

`make -C <target> fmt check` again, over the docs too. Show the user the tree. On their word, commit
the scaffold alone: `chore(repo): scaffold from repokit`. Creating the remote and pushing are the
user's.

Done when `make check` is green on that commit and the target's `git status` is clean. It is a
complete repo: the user may stop here.

## 5. Domain

Same session. Read the target's `AGENTS.md` first: from here its rules and words hold, not
repokit's. Then call `grilling` and `domain-modeling` on the questions noted in step 1 and those the
brief leaves open. Terms and decisions are written as they settle, to the target's paths, in the
files its `AGENTS.md` names.

Commit the docs on the user's word, apart from the scaffold.

Done when no domain question is left that the first feature depends on, and the docs are committed.
End with what is still open and a first feature to suggest; starting it is the user's call.
