#!/usr/bin/env bash
set -euo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "${SCRIPT_PATH%/*}" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"

root="$(require_git_repository)"
git -C "$root" config --local user.name "$EXPECTED_GIT_NAME"
git -C "$root" config --local user.email "$EXPECTED_GIT_EMAIL"
git -C "$root" config --local core.hooksPath .githooks
chmod +x "$root/.githooks/pre-commit" "$root/.githooks/pre-push" "$root/.githooks/commit-msg"

pass "Configured repository-local Git identity."
pass "Installed repository-local hooks (.githooks)."
