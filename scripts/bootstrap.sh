#!/usr/bin/env bash
set -uo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "${SCRIPT_PATH%/*}" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

printf 'SAWA repository bootstrap (v%s)\n\n' "$(scaffold_version)"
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

"$SCRIPT_DIR/git/setup-git.sh" || exit 1
printf '\nRunning project doctor\n'
"$SCRIPT_DIR/doctor.sh"
