#!/usr/bin/env bash
# Regression tests for case-id path traversal validation.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMMON="$REPO_ROOT/scripts/lib/common.sh"
fail=0

expect_valid() {
  local id="$1"
  if ( source "$COMMON"; validate_case_id "$id" ) 2>/dev/null; then
    echo "[ok]   valid case id accepted: $id"
  else
    echo "[FAIL] valid case id rejected: $id"
    fail=1
  fi
}

expect_invalid() {
  local id="$1"
  if ( source "$COMMON"; validate_case_id "$id" ) >/dev/null 2>&1; then
    echo "[FAIL] invalid case id accepted: $id"
    fail=1
  else
    echo "[ok]   invalid case id rejected: $id"
  fi
}

expect_valid "CASE-2026-001"
expect_valid "case_1"
expect_valid "v1.2.3"

expect_invalid "../../etc/passwd"
expect_invalid "../evil"
expect_invalid "a/b"
expect_invalid "a\b"
expect_invalid ""

if (( fail != 0 )); then
  echo "[FAIL] case id validation tests failed"
  exit 1
fi
echo "[PASS] case id validation tests"