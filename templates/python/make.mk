# templates/python: copy to .config/make/python.mk, `include` it after
# base.mk. lefthook.yml's lanes over the whole tree; fmt is the one place ruff
# fixes lint.
check::
	uv run --locked ruff format --check .
	uv run --locked ruff check .
	uv run --locked ty check

fmt::
	uv run --locked ruff format .
	uv run --locked ruff check --fix .

# The lock moves, pyproject.toml's floors stay. The day is pyproject.toml's:
# [tool.uv] exclude-newer = "1 day" - uv holds a younger release.
.PHONY: bump-python outdated-python

bump: bump-python

outdated: outdated-python

bump-python:
	uv lock --upgrade

outdated-python:
	uv lock --upgrade --dry-run
