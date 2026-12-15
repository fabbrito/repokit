# shellcheck shell=bash
# Loaded by every tests/*.bats. lefthook's and commitlint's mechanics are
# theirs to test; these prove only what is ours: the body-bullets rule, and the
# templates copied into a throwaway repo the way a consumer would.

# run -N and bats_test_function.
bats_require_minimum_version 1.11.0

bats_load_library bats-support
bats_load_library bats-assert

# A git hook exports GIT_DIR, GIT_INDEX_FILE and friends: from inside one, they
# would point every `git -C <tmpdir>` back at this repository.
unset GIT_DIR GIT_INDEX_FILE GIT_WORK_TREE GIT_PREFIX GIT_NAMESPACE
unset GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES GIT_COMMON_DIR

src=$(cd "$BATS_TEST_DIRNAME/.." && pwd)

# A consumer repo in $repo: the named templates copied where the README says,
# a lefthook.yml extending them, a Makefile including them, hooks installed.
# base always, and first. The rc guard is left out - it needs mise, and gets
# its own tests.
mkconsumer() {
	local t list='' includes=''
	repo=$(mktemp -d -p "$BATS_TEST_TMPDIR")
	git -C "$repo" init -q
	git -C "$repo" config user.email 'test@example.com'
	git -C "$repo" config user.name 'test'
	mkdir -p "$repo/.config/lefthook" "$repo/.config/make"
	cp "$src/templates/base/commitlint.config.mjs" "$repo/.config/"
	cp "$src/templates/base/make-phony.sh" "$repo/.config/"
	cp "$src/templates/base/upgrade-hints.sh" "$repo/.config/"
	for t in base "$@"; do
		[[ $t == base && -n $list ]] && continue
		cp "$src/templates/$t/lefthook.yml" "$repo/.config/lefthook/$t.yml"
		cp "$src/templates/$t/make.mk" "$repo/.config/make/$t.mk"
		list+="  - .config/lefthook/$t.yml"$'\n'
		includes+="include .config/make/$t.mk"$'\n'
	done
	printf 'extends:\n%s' "$list" >"$repo/lefthook.yml"
	printf '%s' "$includes" >"$repo/Makefile"
	git -C "$repo" add -A
	LEFTHOOK=0 git -C "$repo" commit -qm 'feat: init'
	(cd "$repo" && lefthook install >/dev/null 2>&1)
}

commit() {
	(cd "$repo" && git commit -qm "$1" 2>&1)
}

# stdin closed: a lane handed no paths that falls back to reading it fails
# rather than hangs.
mk() {
	make -C "$repo" --no-print-directory "$@" 2>&1 </dev/null
}

# Nothing staged: a lane that writes never stages.
assert_nothing_staged() {
	run git -C "$repo" diff --cached --name-only
	assert_success
	assert_output ''
}
