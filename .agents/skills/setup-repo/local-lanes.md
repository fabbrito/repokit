# Lanes of the target's own

Each goes in both tiers: `lefthook.yml` for the staged set, the Makefile for the whole tree. A job
never takes a template's name: the extended one wins.

## Credentials and data, always

`.gitignore` skips them; this catches a `git add -f`, and `make check` one that `LEFTHOOK=0` let
through. `data/` stands for each folder the target keeps out of git; with none, drop it.

```yaml
pre-commit:
  jobs:
    - name: refuse-paths
      glob: [".env", "**/.env", ".env.*", "**/.env.*", "data/**"]
      exclude: [".env.example", "**/.env.example"]
      run: echo 'refusing - credentials or data:' {staged_files} >&2; exit 1
```

```make
check::
	@failed=0; while IFS= read -r -d '' file; do \
		case $$file in \
			.env.example | */.env.example) ;; \
			.env | */.env | .env.* | */.env.* | data/*) \
				echo "refusing - credentials or data: $$file" >&2; \
				failed=1 ;; \
		esac; \
	done < <(git ls-files -z --cached --others --exclude-standard); \
	exit $$failed
```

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
