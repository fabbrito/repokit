# repokit - templates a repo copies.
# This repo is its own first consumer: base.mk is included from templates/,
# not copied.
include templates/base/make.mk
include templates/shell/make.mk
include templates/dprint/make.mk
include templates/actions/make.mk

# base.mk defines `deps` first; `help` stays the default.
.DEFAULT_GOAL := help

.PHONY: help test bump-template-workflow preview-template-workflow

# The template's starter workflow sits outside .github/workflows/: the actions
# lanes again over it, and its pins in make upgrade.
check::
	actionlint templates/actions/check.yml
	pinact run --fix=false --no-api templates/actions/check.yml
	zizmor --offline templates/actions/check.yml

bump-template-workflow preview-template-workflow: export GITHUB_TOKEN ?= $(shell gh auth token 2>/dev/null)

bump: bump-template-workflow

preview: preview-template-workflow

bump-template-workflow:
	pinact run -u -m 1 templates/actions/check.yml

preview-template-workflow:
	pinact run -u -m 1 --diff templates/actions/check.yml || [ $$? -eq 1 ]

define HELP_AWK
BEGIN {
	FS = ":.*##"
	printf "\nUsage: make \033[1m<target>\033[0m\n"
}
/^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) }
/^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-22s\033[0m %s\n", $$1, $$2 }
endef
export HELP_AWK

##@ Setup
help: ## show this help
	@awk "$$HELP_AWK" $(MAKEFILE_LIST)

##@ Quality
# bats_load_library finds the helpers on BATS_LIB_PATH: mise's install of each.
bats_lib = $(shell mise where npm:bats-support)/lib/node_modules:$(shell mise where npm:bats-assert)/lib/node_modules

# GNU parallel, when the machine has one, only runs the tests faster: the same
# tests pass or fail without it, so it is no pin.
bats_jobs = $(if $(shell command -v parallel),--jobs $(shell nproc))

test: ## the bats suite - body-bullets + templates through lefthook
	BATS_LIB_PATH='$(bats_lib)' bats $(bats_jobs) $(ARGS) tests/
