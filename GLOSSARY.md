# Context

The vocabulary of repokit, and what each word means _here_. A glossary and nothing else: the
mechanics live in `templates/` and the README, the rules an author upholds in `AGENTS.md`.

Use these words in issues, plans, commits and docs. Where a near-synonym means something else here,
the entry says so.

## Templates

**Template**: The files a repo copies to gain one **Lane** or more: tool **Pins**, hooks, make
targets. Copied, then owned. _Avoid_: preset, scaffold, module

**Base**: The **Template** every **Consumer** copies first, and the only one every other stands
beside. _Avoid_: core, common

**Consumer**: A repo that copied **Templates**. Its **Copies** are its own; nothing ties them back.
_Avoid_: downstream, client, user

**Target**: The new repo a setup is working on, a **Consumer** once the **Copies** land. make's are
always "make targets" beside it. _Avoid_: destination, project

**Copy**: One **Template** file inside a **Consumer**, owned there. _Avoid_: fork, instance

## The gate

**Gate**: What stands between a change and a commit: `make check` over the **Whole tree**, the
pre-commit hook over the **Staged set**. One rule set, two tiers. _Avoid_: CI, test suite

**Lane**: One check and the files it reads - a formatter, a linter, unit tests, a guard against
credentials - run by both tiers of the **Gate**. A **Template** brings one or more. _Avoid_: hook,
job (the hook is the engine that runs lanes)

**Staged set**: The files git staged for this commit: all a hook grades. _Avoid_: working changes,
diff

**Whole tree**: Every file in the repo, untracked included, ignored aside. What make reads. _Avoid_:
repo, codebase

**Split**: The promise every **Template** keeps: hooks grade the **Staged set**, make the **Whole
tree**, and a writer re-stages only what it was handed. _Avoid_: separation

**Config job**: A hook job whose input redefines "formatted" for every file, so it checks the
**Whole tree** - and only checks. _Avoid_: whole-tree hook, global job

## Upgrade

**Pin**: A tool's exact version, held by mise, a plugin list, a lockfile or a **Runtime**'s own
file. A channel such as `stable` is no pin. _Avoid_: version, dependency

**Runtime**: A language toolchain the machine provides - node, bun, uv, Python, Rust. A **Consumer**
may pin one; a **Template** never does. _Avoid_: system tool, SDK

**Upgrade**: Every **Bump**, then the **Gate** over what moved. Without asking to write, a
**Preview** of each. _Avoid_: update

**Bump**: One tool's own updater moving its **Pins**, one step of an **Upgrade**. _Avoid_: update,
upgrade (that is the whole run)

**Preview**: What a **Bump** would move, with nothing written. _Avoid_: dry run, outdated

**Cooling**: Holding back a release younger than a day, in each tool's own setting. _Avoid_:
cooldown (a tool's name), quarantine, delay

**Hand pin**: A **Pin** no tool bumps: an installer's version, a hand-kept URL. _Avoid_: manual pin

**Hint**: The newest release printed beside a **Hand pin**: a changelog to read, never a write.
_Avoid_: suggestion, alert

## Commit messages

**Grader**: What judges one commit message against the policy: it passes, or gives a **Rejection**.
_Avoid_: linter, checker

**Rejection**: The hook refusing a message, saying what is wrong and what to write instead. _Avoid_:
error, lint failure

**Fixture**: A commit message under `tests/commit-msg/` beside the exit code it must grade to.
_Avoid_: sample, example
