# repokit - templates a repo copies.
# This repo is its own first consumer: base.mk is included from templates/,
# not copied.
include templates/base/make.mk
include templates/shell/make.mk
include templates/dprint/make.mk

# base.mk defines `deps` first; `help` stays the default.
.DEFAULT_GOAL := help

.PHONY: help test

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

# scripts/{release,notes,publish}.sh still cut commit-msg-lint's releases: they
# wait to become templates, with no target until then.
