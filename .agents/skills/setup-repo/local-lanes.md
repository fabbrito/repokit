# The target's own lanes, and `.env`

Each lane goes in both tiers: `lefthook.yml` for the staged set, the Makefile for the whole tree. A
job never takes a template's name: the extended one wins.

## Credentials and data, always

`.gitignore` skips them; this catches a `git add -f`, and `make check` one that `LEFTHOOK=0` let
through. `data/` stands for each folder the target keeps out of git; with none, drop it.

```yaml
pre-commit:
  jobs:
    - name: refuse-paths
      glob: [".env", "**/.env", ".env.*", "**/.env.*"]
      exclude: [".env.example", "**/.env.example"]
      run: echo 'refusing - credentials:' {staged_files} >&2; exit 1
    # Apart: the exclude above would let a `data/.env.example` through.
    - name: refuse-data
      glob: ["data/**"]
      run: echo 'refusing - data:' {staged_files} >&2; exit 1
```

```make
check::
	@failed=0; while IFS= read -r -d '' file; do \
		case $$file in \
			data/*) \
				echo "refusing - data: $$file" >&2; failed=1 ;; \
			.env.example | */.env.example) ;; \
			.env | */.env | .env.* | */.env.*) \
				echo "refusing - credentials: $$file" >&2; failed=1 ;; \
		esac; \
	done < <(git ls-files -z --cached --others --exclude-standard); \
	wait $$! || failed=1; \
	exit $$failed
```

## Unit tests in the gate

Only the kind that is offline and takes seconds. The whole kind, not the staged files: a staged
module can break an unstaged test. For Python, `unit` a pytest marker:

```yaml
pre-commit:
  jobs:
    - name: test-unit
      glob: ["**/*.py", "**/pyproject.toml", "**/uv.lock"]
      file_types: [not symlink]
      run: uv run --locked pytest -q -m unit
```

```make
.PHONY: test-unit
test-unit: ## unit tests, offline; in the commit gate
	uv run --locked pytest -q -m unit

check:: test-unit
```

A file the tests read, `.env.example` say, joins the glob.

## A stack in a subfolder

The language templates read the repo root. In the copy, for a stack in `<dir>/`:

- `lefthook.yml`: `root: <dir>/` on every job, and a glob that names a root file gets `**/` before
  it.
- `make.mk`: `cd <dir> &&` before every command: `check::`, `fmt::`, the bump and its preview.
- Files the README sends to the repo root, a lockfile's config say, go to `<dir>/`.

## A stack with no template

Write the lane in the files a template would fill: `.config/lefthook/<t>.yml` and
`.config/make/<t>.mk`, and `.config/mise/conf.d/<t>.toml` for a tool to pin. `shell`'s are the
model. It is the target's: repokit gains a template only when the user asks for one.

## A make target that needs `.env`

`.env` is shell, sourced in the recipe: a `$(pass ...)` in it runs there, and only that recipe's
command sees the values. `set -a` exports them.

A lookup in `.env` is written `KEY=$(pass ...) || return 1`, in `.env.example` too: without the
`return`, one that fails leaves `KEY` empty and the command runs. Never `export KEY=$(...)`:
`export` succeeds whatever the lookup did.

```make
WITH_ENV = [[ -f .env ]] || \
	{ echo 'no .env: cp .env.example .env' >&2; exit 1; }; \
	set -a && . ./.env && set +a &&

.PHONY: serve
serve: ## the server, with .env set
	@$(WITH_ENV) <command>
```

One that runs without `.env` too, tests that skip say:

```make
MAYBE_ENV = if [[ -f .env ]]; then set -a && . ./.env && set +a; fi &&
```
