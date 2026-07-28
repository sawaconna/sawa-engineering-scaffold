#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

printf 'SAWA project doctor\n\n'
failed=0

check_required_tool() {
  local tool="$1"
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool is installed ($("$tool" --version 2>&1 | head -n 1))."
  else
    fail "$tool is required but was not found."
    failed=1
  fi
}

check_optional_tool() {
  local tool="$1"
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$tool is installed ($("$tool" --version 2>&1 | head -n 1))."
  else
    info "$tool is not installed (optional)."
  fi
}

check_required_tool git
check_required_tool gh
check_required_tool node
check_required_tool npm
check_required_tool pnpm
check_optional_tool docker
check_optional_tool vercel

if curl --silent --show-error --fail --head --max-time 10 https://github.com >/dev/null 2>&1; then
  pass "Internet connectivity to github.com is available."
else
  fail "Cannot reach https://github.com."
  failed=1
fi

if require_git_repository >/dev/null; then
  "$SCRIPT_DIR/git/verify-git.sh" || failed=1
else
  failed=1
fi

printf '\n'
if (( failed )); then
  fail "Doctor found one or more problems."
  exit 1
fi
pass "All required checks passed."

