#!/usr/bin/env bash
set -uo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "${SCRIPT_PATH%/*}" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"

require_git_repository >/dev/null || exit 1
failed=0
verify_git_identity || failed=1
verify_origin || failed=1
verify_branch || failed=1
verify_gh_auth || failed=1
verify_hooks || failed=1

if (( failed )); then
  fail "Git policy verification failed."
  exit 1
fi
pass "Git policy verification complete."
