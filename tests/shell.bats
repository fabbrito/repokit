#!/usr/bin/env bats
# shellcheck disable=SC2154 # src and repo are test_helper's, through load
# templates/shell: shfmt writes and re-stages on commit, shellcheck refuses;
# make reads the whole tree and never stages.

load test_helper

unformatted='#!/bin/bash\nif true;then echo hi;fi\n'
formatted='#!/bin/bash
if true; then echo hi; fi'

setup() {
	mkconsumer shell
}

@test "shell/an unformatted file commits, formatted" {
	printf %b "$unformatted" >"$repo/a.sh"
	git -C "$repo" add a.sh
	run -0 commit 'feat: add a'
	run -0 git -C "$repo" show HEAD:a.sh
	assert_output "$formatted"
}

@test "shell/a shellcheck finding refuses the commit" {
	printf 'x=1\n' >"$repo/a.sh"
	git -C "$repo" add a.sh
	run -1 commit 'feat: add a'
}

# The target would fail shellcheck, and is no .sh itself: only a lane handed
# the link could refuse this commit.
@test "shell/a symlink never reaches a hook" {
	printf 'x=1\n' >"$repo/target"
	ln -s target "$repo/link.sh"
	git -C "$repo" add target link.sh
	run -0 commit 'feat: add a link'
}

# make check: the whole tree, untracked included, and no lane that writes.
@test "shell/check sees an untracked file, and never writes or stages" {
	printf %b "$unformatted" >"$repo/new.sh"
	run -2 mk check
	run -0 cat "$repo/new.sh"
	refute_output --partial 'if true; then'
	assert_nothing_staged
}

# A committed file is in the tree too: check is not the working changes.
@test "shell/check sees a committed file" {
	printf %b "$unformatted" >"$repo/old.sh"
	git -C "$repo" add old.sh
	LEFTHOOK=0 git -C "$repo" commit -qm 'feat: old'
	run -2 mk check
}

@test "shell/fmt writes, and stages nothing" {
	printf %b "$unformatted" >"$repo/new.sh"
	run -0 mk fmt
	run -0 cat "$repo/new.sh"
	assert_output "$formatted"
	assert_nothing_staged
}

# No shell file: no lane runs - shellcheck handed nothing fails.
@test "shell/check with no shell file passes" {
	run -0 mk check
}

# A dangling symlink would fail shellcheck for the wrong reason.
@test "shell/check skips a symlink, dangling or not" {
	printf 'x=1\n' >"$repo/target"
	ln -s target "$repo/link.sh"
	ln -s nowhere "$repo/dangling.sh"
	run -0 mk check
}

# A vendored tree is out by `.editorconfig`, for both tools.
@test "shell/check skips what .editorconfig ignores" {
	mkdir -p "$repo/vendor"
	printf 'x=1\n' >"$repo/vendor/a.sh"
	printf '[vendor/**]\nignore = true\n' >"$repo/.editorconfig"
	run -0 mk check
}
