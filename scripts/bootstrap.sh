#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

printf 'SAWA repository bootstrap\n\n'
require_git_repository >/dev/null || exit 1

failed=0
for tool in git gh node npm; do
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool is installed."
  else
    fail "$tool is required but was not found."
    failed=1
  fi
done

if (( failed )); then
  fail "Install required tooling before bootstrapping."
  exit 1
fi

if ! "$SCRIPT_DIR/git/setup-git.sh"; then
  fail "Repository-local Git setup failed."
  exit 1
fi

printf '\nReadiness report\n'
if "$SCRIPT_DIR/git/verify-git.sh"; then
  pass "Repository is ready for SAWA development."
else
  fail "Setup is installed, but one or more readiness checks failed."
  exit 1
fi

