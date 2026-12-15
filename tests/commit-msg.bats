#!/usr/bin/env bats
# shellcheck disable=SC2154 # src and repo are test_helper's, through load
# body-bullets and the policy around it: tests/commit-msg/<name>.msg, graded
# under that dir's config, exits as <name>.expect says.

load test_helper

# Grading is text in, exit code out - but the rebase check asks git, so it runs
# inside a repo. Its own, never this one: a rebase in progress here would pass
# every fixture.
setup() {
	fixture_repo=$BATS_TEST_TMPDIR/fixture
	git init -q "$fixture_repo"
	mkdir -p "$fixture_repo/tests"
	cp -R "$src/tests/commit-msg" "$fixture_repo/tests/commit-msg"
}

# grade <name>: the config imports templates/base's, so it is read from $src;
# its scope roots resolve against the fixture repo it stands in.
grade() {
	(cd "$fixture_repo" &&
		commitlint --strict -g "$src/tests/commit-msg/commitlint.config.mjs" \
			--edit "$fixture_repo/tests/commit-msg/$1.msg" 2>&1)
}

# A rejection may speak; a pass must not.
grades_as_expected() {
	local want
	want=$(<"$src/tests/commit-msg/$1.expect")
	run -"$want" grade "$1"
	if ((want == 0)); then
		refute_output
	fi
}

for msg in "$BATS_TEST_DIRNAME"/commit-msg/*.msg; do
	name=${msg##*/}
	name=${name%.msg}
	bats_test_function --description "commit-msg/$name" -- \
		grades_as_expected "$name"
done

# body-bullets is ours: its rejections say what to write, not just what is
# wrong.
@test "commit-msg/bad-scope names the scopes" {
	run -3 grade bad-scope
	assert_output --partial 'alpha'
}

@test "commit-msg/wrapped prose is one rejection, written as a bullet" {
	run -3 grade bad-prose-body
	assert_output --partial 'body is prose, not bullets (lines 3-5)'
	assert_output --partial 'write: - the hook rejected'
}

# Not "prefix a dash": the next pass would reject that as a third bullet.
@test "commit-msg/a wrapped bullet names the wrap, not a dash" {
	run -3 grade bad-wrapped-bullet
	assert_output --partial 'bullet wraps across lines 3-4'
	refute_output --partial 'write: -'
}

@test "commit-msg/a stray trailer says where trailers go" {
	run -3 grade bad-blank-between-trailers
	assert_output --partial 'one block at the end'
}

# config-conventional has no rule for a scope that is there and empty.
@test "commit-msg/an empty scope is named, with what to write" {
	run -3 grade bad-empty-scope
	assert_output --partial 'empty scope'
	assert_output --partial 'write: drop the parens'
}

# A rebase replays messages it did not author.
@test "commit-msg/mid-rebase grades nothing" {
	mkdir -p "$fixture_repo/.git/rebase-merge"
	run -0 grade bad-shape
}
