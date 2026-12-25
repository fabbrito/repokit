#!/usr/bin/env bats
# shellcheck disable=SC2154 # src and repo are test_helper's, through load
# The split every template promises, read off lefthook's merged config rather
# than run: most templates call tools this repo does not pin, and their lanes
# are those tools' business. What is ours is the shape.

load test_helper

# lefthook's merged config, as JSON.
dump() {
	(cd "$repo" && lefthook dump --format json 2>/dev/null)
}

validates() {
	mkconsumer "$1"
	cd "$repo" || return
	run -0 lefthook validate
}

# A job handed paths skips symlinks; a job re-stages only when handed the
# staged paths - a whole-tree writer would leave the rest unstaged.
keeps_the_split() {
	mkconsumer "$1"
	run -0 jq -r '
		(.["pre-commit"].jobs // [])[]
		| select(
			((.run | test("\\{(staged_)?files\\}")) and
				((.file_types // []) | index("not symlink") | not))
			or (.stage_fixed and (.run | test("\\{staged_files\\}") | not))
		)
		| "pre-commit/\(.name)"' <<<"$(dump)"
	refute_output
}

# pre-commit and commit-msg only: the whole tree is make.mk's.
has_no_whole_tree_hook() {
	mkconsumer "$1"
	run -0 jq -r 'keys[] | select(test("^(check|fix)$"))' <<<"$(dump)"
	refute_output
}

# -n: the recipes, not the tools - this repo pins few of them.
parses_beside_base() {
	mkconsumer "$1"
	run -0 mk -n check fmt
}

# `bump: bump-x` is the wiring, and every bump has a preview beside it,
# `preview: preview-x`: make's database, read like make-phony's.
wires_its_bumps() {
	local line bump prereqs='' previews='' bump_re='^(bump-[a-z0-9-]+):'
	mkconsumer "$1"
	while IFS= read -r line; do
		[[ $line == 'bump: '* ]] && prereqs="$line "
		[[ $line == 'preview: '* ]] && previews="$line "
	done < <(mk -pRrq :)
	while IFS= read -r line; do
		[[ $line =~ $bump_re ]] || continue
		bump=${BASH_REMATCH[1]}
		assert_regex "$prereqs" " $bump "
		assert_regex "$previews" " ${bump/bump-/preview-} "
	done <"$src/templates/$1/make.mk"
}

# In a consumer: here make-phony reads no templates/*/make.mk.
declares_its_phony() {
	mkconsumer "$1"
	cd "$repo" || return
	run -0 .config/make-phony.sh
}

# One test per template and promise: a failure names both.
for dir in "$BATS_TEST_DIRNAME"/../templates/*/; do
	t=${dir%/}
	t=${t##*/}
	for check in validates keeps_the_split has_no_whole_tree_hook \
		parses_beside_base wires_its_bumps declares_its_phony; do
		bats_test_function --description "templates/$t ${check//_/ }" -- \
			"$check" "$t"
	done
done
