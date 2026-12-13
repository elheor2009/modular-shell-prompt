#!/usr/bin/env bash
# Smoke tests for the prompt modules. No network, no external tools.

set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
failures=0

check() {
  local label="$1"
  shift
  if "$@"; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s\n' "$label"
    failures=$((failures + 1))
  fi
}

# shellcheck source=/dev/null
. "${ROOT}/prompt/core.sh"
# shellcheck source=/dev/null
. "${ROOT}/prompt/git.sh"
# shellcheck source=/dev/null
. "${ROOT}/prompt/status.sh"

test_separator_from_config() {
  [ "$PROMPT_SEPARATOR" = " " ]
}

test_missing_key_falls_back() {
  [ "$(prompt_config_get no_such_key fallback)" = "fallback" ]
}

test_trim_keeps_short_path() {
  [ "$(prompt_trim_path '/a/b' 3)" = "/a/b" ]
}

test_trim_shortens_long_path() {
  [ "$(prompt_trim_path '/a/b/c/d/e' 2)" = ".../c/d/e" ]
}

test_join_skips_empty_segments() {
  [ "$(prompt_join '' one '' two)" = "one two" ]
}

test_paint_keeps_text() {
  local painted
  painted="$(prompt_paint green hello)"
  case "$painted" in
    *hello*) return 0 ;;
    *) return 1 ;;
  esac
}

test_ps1_is_populated() {
  prompt_update_ps1
  [ -n "$PS1" ]
}

test_exit_segment_quiet_on_success() {
  [ -z "$(prompt_segment_exit 0)" ]
}

test_exit_segment_reports_code() {
  local out
  out="$(prompt_segment_exit 7)"
  case "$out" in
    *7*) return 0 ;;
    *) return 1 ;;
  esac
}

check "separator comes from prompt.toml" test_separator_from_config
check "missing config key uses fallback" test_missing_key_falls_back
check "short path is left alone" test_trim_keeps_short_path
check "long path is shortened" test_trim_shortens_long_path
check "join skips empty segments" test_join_skips_empty_segments
check "paint keeps the text" test_paint_keeps_text
check "PS1 is populated" test_ps1_is_populated
check "exit segment quiet on success" test_exit_segment_quiet_on_success
check "exit segment reports the code" test_exit_segment_reports_code

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures"
  exit 1
fi
printf 'all checks passed\n'
