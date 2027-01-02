#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR" || exit 2

if [[ -n "${GODOT_BIN:-}" ]]; then
	GODOT="$GODOT_BIN"
else
	GODOT=""
	for candidate in godot godot4 godot-mono; do
		if command -v "$candidate" >/dev/null 2>&1; then
			GODOT="$(command -v "$candidate")"
			break
		fi
	done
fi

if [[ "$GODOT" != */* ]]; then
	GODOT="$(command -v "$GODOT" 2>/dev/null || true)"
fi
if [[ -z "$GODOT" || ! -x "$GODOT" ]]; then
	printf 'Godot introuvable. Définis GODOT_BIN avec le chemin du binaire Godot 4.\n' >&2
	exit 2
fi

TIMEOUT_SECONDS="${TEST_TIMEOUT:-180}"
RUN_TMP="$(mktemp -d "${TMPDIR:-/tmp}/jeu3dd-tests.XXXXXX")"
passed=0
failed=0
skipped=0
index=0
cleanup() {
	if [[ $failed -eq 0 ]]; then
		rm -rf "$RUN_TMP"
	else
		printf 'Logs conservés dans %s\n' "$RUN_TMP" >&2
	fi
}
trap cleanup EXIT

mapfile -t TEST_FILES < <(find tests -type f -name '*.gd' -print | sort)
if [[ ${#TEST_FILES[@]} -eq 0 ]]; then
	printf 'Aucun test GDScript trouvé.\n' >&2
	exit 2
fi

for test_file in "${TEST_FILES[@]}"; do
	index=$((index + 1))
	test_home="$RUN_TMP/home-$index"
	test_log="$RUN_TMP/test-$index.log"
	mkdir -p "$test_home"
	HOME="$test_home" \
	XDG_CONFIG_HOME="$test_home/.config" \
	XDG_DATA_HOME="$test_home/.local/share" \
	XDG_CACHE_HOME="$test_home/.cache" \
	timeout "$TIMEOUT_SECONDS" "$GODOT" --headless --path "$ROOT_DIR" --script "$ROOT_DIR/$test_file" >"$test_log" 2>&1
	status=$?
	if grep -Eq 'SCRIPT ERROR|Parse Error|Compile Error|Failed to load|Failed loading|Error parsing' "$test_log"; then
		status=1
	fi
	if [[ $status -eq 0 ]]; then
		printf 'PASS %s\n' "$test_file"
		if [[ "${VERBOSE:-0}" == "1" ]]; then
			cat "$test_log"
		fi
		passed=$((passed + 1))
	else
		printf 'FAIL %s (exit %d)\n' "$test_file" "$status"
		cat "$test_log"
		failed=$((failed + 1))
	fi
done

printf '\nSUMMARY total=%d pass=%d fail=%d skip=%d\n' "${#TEST_FILES[@]}" "$passed" "$failed" "$skipped"
if [[ $failed -ne 0 ]]; then
	exit 1
fi
exit 0
