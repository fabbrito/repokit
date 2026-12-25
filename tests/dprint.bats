#!/usr/bin/env bats
# shellcheck disable=SC2154 # src and repo are test_helper's, through load
# templates/dprint: the preview filters dprint's output, never its errors.

load test_helper

@test "dprint/a failing preview says what dprint said" {
	mkconsumer dprint
	echo '{ broken' >"$repo/dprint.json"
	run -2 mk preview-dprint
	assert_output --partial 'Error deserializing'
}
