#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="$ROOT_DIR/tests/run_tests.sh"
TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/jeu3dd-runner-test.XXXXXX")"
trap 'rm -rf "$TMP_ROOT"' EXIT
FAKE_GODOT="$TMP_ROOT/fake-godot"

cat > "$FAKE_GODOT" <<'__FAKE_GODOT__'
#!/usr/bin/env bash
script="${@: -1}"
case "${script##*/}" in
	pass.gd)
		printf 'FIXTURE_PASS\n'
		exit 0
		;;
	fail.gd)
		printf 'FIXTURE_FAIL\n'
		exit 1
		;;
	skip.gd)
		printf 'TEST_SKIP: raison volontaire\n'
		exit 77
		;;
	missing_marker.gd)
		exit 77
		;;
	error_with_marker.gd)
		printf 'TEST_SKIP: ne doit pas être ignoré\n'
		printf 'SCRIPT ERROR: fixture intentionnelle\n'
		exit 77
		;;
	marker_without_code.gd)
		printf 'TEST_SKIP: marqueur sans code 77\n'
		exit 0
		;;
	empty_reason.gd)
		printf 'TEST_SKIP:\n'
		exit 77
		;;
	*)
		printf 'Fixture inconnue\n'
		exit 1
		;;
esac
__FAKE_GODOT__
chmod +x "$FAKE_GODOT"

failures=0

fail() {
	printf 'FAIL: %s\n' "$*" >&2
	failures=$((failures + 1))
}

assert_status() {
	if [[ "$RUN_STATUS" -ne "$1" ]]; then
		fail "code de sortie attendu $1, obtenu $RUN_STATUS"
	fi
}

assert_contains() {
	if ! grep -Fq -- "$2" "$1"; then
		fail "texte absent de $1 : $2"
		cat "$1" >&2
	fi
}

new_case() {
	CASE_ROOT="$TMP_ROOT/$1"
	mkdir -p "$CASE_ROOT/tests" "$CASE_ROOT/tmp" || exit 2
	cp "$RUNNER" "$CASE_ROOT/tests/run_tests.sh" || exit 2
}

fixture() {
	printf 'extends SceneTree\n' > "$CASE_ROOT/tests/$1.gd"
}

run_case() {
	GODOT_BIN="$FAKE_GODOT" TMPDIR="$CASE_ROOT/tmp" bash "$CASE_ROOT/tests/run_tests.sh" >"$CASE_ROOT/output.log" 2>&1
	RUN_STATUS=$?
}

new_case pass
fixture pass
run_case
assert_status 0
assert_contains "$CASE_ROOT/output.log" "PASS tests/pass.gd"
assert_contains "$CASE_ROOT/output.log" "SUMMARY total=1 pass=1 fail=0 skip=0"

new_case fail
fixture fail
run_case
assert_status 1
assert_contains "$CASE_ROOT/output.log" "FAIL tests/fail.gd (exit 1)"
assert_contains "$CASE_ROOT/output.log" "SUMMARY total=1 pass=0 fail=1 skip=0"

new_case skip
fixture skip
run_case
assert_status 0
assert_contains "$CASE_ROOT/output.log" "SKIP tests/skip.gd — raison volontaire"
assert_contains "$CASE_ROOT/output.log" "SUMMARY total=1 pass=0 fail=0 skip=1"

new_case invalid
fixture missing_marker
fixture error_with_marker
fixture marker_without_code
fixture empty_reason
run_case
assert_status 1
assert_contains "$CASE_ROOT/output.log" "FAIL tests/missing_marker.gd (exit 77)"
assert_contains "$CASE_ROOT/output.log" "FAIL tests/error_with_marker.gd (exit 77)"
assert_contains "$CASE_ROOT/output.log" "FAIL tests/marker_without_code.gd (exit 0)"
assert_contains "$CASE_ROOT/output.log" "FAIL tests/empty_reason.gd (exit 77)"
assert_contains "$CASE_ROOT/output.log" "SUMMARY total=4 pass=0 fail=4 skip=0"

if [[ $failures -ne 0 ]]; then
	printf 'RUNNER_MECHANISM_TESTS_FAILED: %d\n' "$failures" >&2
	exit 1
fi
printf 'RUNNER_MECHANISM_TESTS_OK\n'
