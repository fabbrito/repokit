#!/usr/bin/env bats
# shellcheck disable=SC2154 # src and repo are test_helper's, through load
# templates/base: the message grader, the rc, and make's targets, in a consumer.

load test_helper

setup() {
	mkconsumer
}

# base calls commitlint from PATH, with the copied config, on the message.
@test "base/a bad message is refused by commitlint" {
	printf 'x\n' >"$repo/a.txt"
	git -C "$repo" add a.txt
	run -1 commit 'nope'
	assert_output --partial '[type-empty]'
}

@test "base/a good message commits" {
	printf 'x\n' >"$repo/a.txt"
	git -C "$repo" add a.txt
	run -0 commit 'feat(repo): add a'
}

# `lefthook run` ignores an unknown key; base's validate job does not - and it
# watches the copied templates, not just lefthook.yml.
@test "base/a typo in a copied template refuses the commit" {
	mkconsumer shell
	printf 'pre-commit:\n  paralel: true\n' >>"$repo/.config/lefthook/shell.yml"
	git -C "$repo" add .config/lefthook/shell.yml
	run -1 commit 'feat: tune hooks'
}

# The generated hook sources the rc before it finds lefthook. No mise must fail
# the hook, never fall back to whatever else is on PATH.
@test "base/no mise refuses the commit, saying what to install" {
	local bin=$BATS_TEST_TMPDIR/bin
	cp "$src/templates/base/lefthook-rc.sh" "$repo/.config/lefthook-rc.sh"
	# The hook needs git, sh and lefthook - and nothing named mise.
	mkdir "$bin"
	ln -s "$(command -v lefthook)" "$bin/lefthook"
	printf 'x\n' >"$repo/a.txt"
	git -C "$repo" add -A
	run -1 env -C "$repo" PATH="$bin:/usr/bin:/bin" git commit -qm 'feat: a'
	assert_output --partial 'mise not on PATH'
}

# A mise that fails must not leave the hook on the system's tools.
@test "base/a broken mise config refuses the commit" {
	cp "$src/templates/base/lefthook-rc.sh" "$repo/.config/lefthook-rc.sh"
	mkdir -p "$repo/.config/mise/conf.d"
	echo '[tools' >"$repo/.config/mise/conf.d/base.toml"
	printf 'x\n' >"$repo/a.txt"
	git -C "$repo" add a.txt
	run -1 commit 'feat: a'
}

# With mise and node on PATH and nothing else, the rc is how the hook finds
# lefthook and commitlint: a commit that lands is the pins reached through it.
# node is the machine's runtime, not a pin - global mise locally, CI's setup.
@test "base/the rc puts the pinned tools on PATH" {
	local bin=$BATS_TEST_TMPDIR/bin
	cp "$src/templates/base/lefthook-rc.sh" "$repo/.config/lefthook-rc.sh"
	mkdir -p "$repo/.config/mise/conf.d" "$bin"
	cp "$src/templates/base/mise.toml" "$repo/.config/mise/conf.d/base.toml"
	ln -s "$(command -v mise)" "$bin/mise"
	local node
	node=$(command -v node) || fail 'node not on PATH'
	printf 'x\n' >"$repo/a.txt"
	git -C "$repo" add -A
	run -0 env -C "$repo" MISE_TRUSTED_CONFIG_PATHS="$repo" \
		PATH="$bin:${node%/*}:/usr/bin:/bin" git commit -qm 'feat: a'
}

# A documented target that is not .PHONY is refused, by make and the hook
# alike: a dir of its name would make it "up to date". Declared, it passes.
@test "base/an undeclared target fails make check and the commit" {
	printf '\nbuild: ## build it\n\t@:\n' >>"$repo/Makefile"
	mkdir "$repo/build"
	run -2 mk check
	assert_output --partial 'not .PHONY: Makefile: build'
	git -C "$repo" add Makefile
	run -1 commit 'feat: build'
}

@test "base/a declared target passes make check" {
	printf '\nbuild: ## build it\n\t@:\n.PHONY: build\n' >>"$repo/Makefile"
	mkdir "$repo/build"
	run -0 mk check
}

# A repo appends its own deps as another `deps::`: base's tools install first,
# and `hooks` installs none. -n: the recipes, not a real install.
@test "base/deps installs the tools, then the repo's" {
	printf 'deps::\n\techo repo-deps\n' >>"$repo/Makefile"
	run -0 mk -n deps
	assert_output --partial $'mise install\necho repo-deps'
}

@test "base/hooks installs no tools" {
	run -0 mk -n hooks
	refute_output --partial 'mise install'
}

# `bump`'s first prerequisite. Only tracked dirt stops it - an untracked file is
# in no diff - and split over two lines the guard was a syntax error.
@test "base/the upgrade guard passes a clean tree and an untracked file" {
	run -0 mk upgrade-guard
	printf 'x\n' >"$repo/new"
	run -0 mk upgrade-guard
}

@test "base/a staged file stops the upgrade guard, saying what to do" {
	printf 'x\n' >"$repo/new"
	git -C "$repo" add new
	run -2 mk upgrade-guard
	assert_output --partial 'the tree is dirty; commit first'
}

@test "base/an unstaged edit stops the upgrade guard" {
	printf '\n' >>"$repo/Makefile"
	run -2 mk upgrade-guard
}

# Preview unless APPLY=1, which alone writes; a typo is refused. Hints run
# either way, first.
@test "base/upgrade previews and writes nothing" {
	run -0 mk -n upgrade
	assert_output --partial 'mise outdated --bump --no-global'
	refute_output --partial 'mise upgrade'
}

@test "base/upgrade APPLY=1 hints first, then bumps" {
	run -0 mk -n upgrade APPLY=1
	assert_output --partial $'.config/upgrade-hints.sh\nchanges=$(git status'
	assert_output --partial 'mise upgrade --bump --no-global'
}

@test "base/upgrade APPLY=yes is refused, saying why" {
	run -2 mk -n upgrade APPLY=yes
	assert_output --partial 'APPLY is 1 or unset'
}

# No pins file, nothing to do; a row off by a tab, or of an unknown kind, stops
# before any lookup goes wrong.
@test "base/hints without a pins file say nothing" {
	cd "$repo" || return
	run -0 .config/upgrade-hints.sh
	refute_output
}

@test "base/hints refuse a short row, counting its fields" {
	cd "$repo" || return
	printf '# a comment\ngithub\tx\tf\ts/x//p\n' >.config/upgrade-pins.tsv
	run -1 .config/upgrade-hints.sh
	assert_output --partial '4 fields, want 5'
}

@test "base/hints refuse an unknown kind, naming it" {
	cd "$repo" || return
	printf 'gitlab\tx\tf\ts/x//p\to/r\n' >.config/upgrade-pins.tsv
	run -1 .config/upgrade-hints.sh
	assert_output --partial "unknown kind 'gitlab'"
}

@test "base/hints read a last row without its newline" {
	cd "$repo" || return
	printf 'gitlab\tx\tf\ts/x//p\to/r' >.config/upgrade-pins.tsv
	run -1 .config/upgrade-hints.sh
	assert_output --partial "unknown kind 'gitlab'"
}

# lefthook refuses to install while one is left.
@test "base/hooks clears a core.hooksPath set twice" {
	mkdir -p "$repo/.config/mise/conf.d"
	cp "$src/templates/base/mise.toml" "$repo/.config/mise/conf.d/base.toml"
	git -C "$repo" config --add core.hooksPath one
	git -C "$repo" config --add core.hooksPath two
	run -0 mk hooks
}

# A git that fails prints nothing, as a clean tree does.
@test "base/upgrade-guard refuses when git status fails" {
	GIT_DIR=$BATS_TEST_TMPDIR/none run -2 mk upgrade-guard
	assert_output --partial 'not a git repository'
}

# An argument is any process's to read: the token goes by stdin, and without
# one curl is handed no header.
@test "base/upgrade-hints keeps the token out of curl's arguments" {
	local bin=$BATS_TEST_TMPDIR/bin
	mkdir "$bin"
	cat >"$bin/curl" <<-'EOF'
		#!/usr/bin/env bash
		set -uo pipefail
		echo "args: $*" >&2
		[[ $* == *'-H @-'* ]] && sed 's/^/stdin: /' >&2
		echo '{"tag_name": "v2"}'
	EOF
	chmod +x "$bin/curl"
	cd "$repo" || return
	echo v1 >f
	printf 'github\tx\tf\tp\to/r\n' >.config/upgrade-pins.tsv
	GITHUB_TOKEN=tok PATH=$bin:$PATH run -0 .config/upgrade-hints.sh
	assert_line 'stdin: Authorization: Bearer tok'
	assert_line --partial 'x: v1 -> v2'
	refute_line --regexp '^args: .*tok'
	GITHUB_TOKEN='' PATH=$bin:$PATH run -0 .config/upgrade-hints.sh
	assert_line --partial 'x: v1 -> v2'
	refute_output --partial '@-'
}

# A gh in front of the real one: it logs each call, then runs the line given.
stub_gh() {
	mkdir -p "$BATS_TEST_TMPDIR/bin"
	printf '#!/usr/bin/env bash\nset -uo pipefail\necho call >>%q\n%s\n' \
		"$BATS_TEST_TMPDIR/gh-calls" "$1" >"$BATS_TEST_TMPDIR/bin/gh"
	chmod +x "$BATS_TEST_TMPDIR/bin/gh"
	PATH=$BATS_TEST_TMPDIR/bin:$PATH
	unset GITHUB_TOKEN
	cat >>"$repo/Makefile" <<-'EOF'
		use-a use-b: export GITHUB_TOKEN ?= $(gh_token)
		use-a use-b: ; @echo "$@ [$$GITHUB_TOKEN]"
	EOF
}

# Whatever fails gh, the lookups go on without a token, told why once.
@test "base/a failing gh is asked once, says why, and stops nothing" {
	stub_gh 'echo "gh: signed out" >&2; exit 1'
	run -0 mk upgrade-hints use-a use-b
	assert_line 'gh: signed out'
	assert_line --partial 'no token from gh'
	assert_line 'use-a []'
	assert_line 'use-b []'
	run -0 cat "$BATS_TEST_TMPDIR/gh-calls"
	assert_output 'call'
}

@test "base/gh's token reaches every lookup, gh asked once" {
	stub_gh 'echo tok'
	run -0 mk use-a use-b
	assert_output $'use-a [tok]\nuse-b [tok]'
	run -0 cat "$BATS_TEST_TMPDIR/gh-calls"
	assert_output 'call'
}

@test "base/a GITHUB_TOKEN already set leaves gh alone" {
	stub_gh 'exit 1'
	GITHUB_TOKEN=mine run -0 mk use-a
	assert_output 'use-a [mine]'
	[[ ! -e $BATS_TEST_TMPDIR/gh-calls ]]
}
