#!/usr/bin/env bash
set -uo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PASS=0
FAIL=0

printf '%s\n' '========================================' ' Linux Administration Toolkit - Tests' '========================================'

if bash "$PROJECT_DIR/tests/test_scripts.sh"; then
    PASS=$((PASS + 1))
    printf '[PASS] Administrative script test suite\n'
else
    FAIL=$((FAIL + 1))
    printf '[FAIL] Administrative script test suite\n'
fi

if bash "$PROJECT_DIR/tests/test_programs.sh"; then
    PASS=$((PASS + 1))
    printf '[PASS] Programming examples test suite\n'
else
    FAIL=$((FAIL + 1))
    printf '[FAIL] Programming examples test suite\n'
fi

printf '\n========================================\n'
printf 'Final suite summary: %d passed, %d failed\n' "$PASS" "$FAIL"
printf 'Exit status: %s\n' "$([ "$FAIL" -eq 0 ] && echo SUCCESS || echo FAILURE)"
printf '========================================\n'

[ "$FAIL" -eq 0 ]
