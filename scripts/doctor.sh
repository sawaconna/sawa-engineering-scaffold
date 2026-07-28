#!/usr/bin/env bash
set -uo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "${SCRIPT_PATH%/*}" && pwd)"
source "$SCRIPT_DIR/lib/common.sh"

printf 'SAWA project doctor\n'
printf 'Engineering Scaffold Version: %s\n\n' "$(scaffold_version)"
failed=0

check_required_tool() {
  local label="$1" tool="$2"
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$label: $("$tool" --version 2>&1 | head -n 1)"
  else
    fail "$label: required but not found."
    failed=1
  fi
}

check_optional_tool() {
  local label="$1" tool="$2"
  if command -v "$tool" >/dev/null 2>&1; then
    pass "$label: $("$tool" --version 2>&1 | head -n 1)"
  else
    info "$label: not installed (optional)."
  fi
}

if require_git_repository >/dev/null; then
  pass "Repository Status: Git repository detected."
  if [[ -z "$(git status --porcelain 2>/dev/null)" ]]; then
    pass "Repository Status: working tree is clean."
  else
    info "Repository Status: working tree has uncommitted changes."
  fi
else
  failed=1
fi
verify_origin || failed=1
verify_git_identity || failed=1
verify_gh_auth || failed=1
verify_branch || failed=1
verify_hooks || failed=1
check_required_tool "Git" git
check_required_tool "Node" node
check_required_tool "npm" npm
check_optional_tool "pnpm" pnpm
check_optional_tool "Docker" docker
check_optional_tool "Vercel CLI" vercel

if command -v curl >/dev/null 2>&1 &&
   curl --silent --show-error --fail --head --max-time 10 https://github.com >/dev/null 2>&1; then
  pass "Internet: github.com is reachable."
else
  fail "Internet: cannot reach https://github.com (curl is required)."
  failed=1
fi

printf '\n'
if (( failed )); then
  fail "Overall: FAIL"
  exit 1
fi
pass "Overall: PASS"
