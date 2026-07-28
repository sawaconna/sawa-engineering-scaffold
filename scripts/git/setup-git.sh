#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/common.sh"

root="$(require_git_repository)"

git -C "$root" config --local user.name "$SAWA_GIT_NAME"
git -C "$root" config --local user.email "$SAWA_GIT_EMAIL"
git -C "$root" config --local core.hooksPath .githooks

pass "Configured repository-local Git identity."
pass "Configured repository-local hooks path (.githooks)."

