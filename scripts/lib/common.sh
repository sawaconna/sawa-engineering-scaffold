#!/usr/bin/env bash

# Shared, sourceable policy helpers. Keep this file free of side effects.

SAWA_GIT_NAME="sawaconna"
SAWA_GIT_EMAIL="272662102+sawaconna@users.noreply.github.com"
SAWA_GITHUB_OWNER="sawaconna"

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1" >&2; }
info() { printf 'INFO  %s\n' "$1"; }

repo_root() {
  git rev-parse --show-toplevel 2>/dev/null
}

require_git_repository() {
  local root
  root="$(repo_root)" || {
    fail "Run this command inside a Git repository."
    return 1
  }
  printf '%s\n' "$root"
}

verify_git_identity() {
  local name email failed=0
  name="$(git config --local --get user.name 2>/dev/null || true)"
  email="$(git config --local --get user.email 2>/dev/null || true)"

  if [[ "$name" == "$SAWA_GIT_NAME" ]]; then
    pass "Repository Git user.name is $SAWA_GIT_NAME."
  else
    fail "Repository Git user.name must be '$SAWA_GIT_NAME' (found '${name:-unset}')."
    failed=1
  fi

  if [[ "$email" == "$SAWA_GIT_EMAIL" ]]; then
    pass "Repository Git user.email is $SAWA_GIT_EMAIL."
  else
    fail "Repository Git user.email must be '$SAWA_GIT_EMAIL' (found '${email:-unset}')."
    failed=1
  fi

  return "$failed"
}

verify_origin() {
  local origin
  origin="$(git remote get-url origin 2>/dev/null || true)"
  if [[ "$origin" =~ ^git@github\.com:${SAWA_GITHUB_OWNER}/[^/]+(\.git)?$ ]] ||
     [[ "$origin" =~ ^https://github\.com/${SAWA_GITHUB_OWNER}/[^/]+(\.git)?$ ]]; then
    pass "Origin belongs to github.com/$SAWA_GITHUB_OWNER ($origin)."
    return 0
  fi

  fail "Origin must be git@github.com:$SAWA_GITHUB_OWNER/<repo>.git or https://github.com/$SAWA_GITHUB_OWNER/<repo>.git (found '${origin:-unset}')."
  return 1
}

current_branch() {
  git symbolic-ref --quiet --short HEAD 2>/dev/null || true
}

verify_branch() {
  local branch
  branch="$(current_branch)"

  if [[ -z "$branch" ]]; then
    fail "A named branch is required; detached HEAD is not allowed."
    return 1
  fi

  case "$branch" in
    feature/*|bugfix/*|hotfix/*|release/*)
      pass "Branch '$branch' follows SAWA policy."
      return 0
      ;;
    main|staging)
      fail "Direct commits and pushes on protected branch '$branch' are not allowed."
      return 1
      ;;
    *)
      fail "Branch '$branch' must use feature/, bugfix/, hotfix/, or release/."
      return 1
      ;;
  esac
}

verify_gh_auth() {
  local account
  if ! command -v gh >/dev/null 2>&1; then
    fail "GitHub CLI (gh) is required."
    return 1
  fi

  if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    fail "GitHub CLI is not authenticated to github.com. Run 'gh auth login'."
    return 1
  fi

  account="$(gh api user --jq .login 2>/dev/null || true)"
  if [[ "$account" == "$SAWA_GITHUB_OWNER" ]]; then
    pass "GitHub CLI is authenticated as $SAWA_GITHUB_OWNER."
    return 0
  fi

  fail "GitHub CLI must be authenticated as '$SAWA_GITHUB_OWNER' (found '${account:-unknown}')."
  return 1
}

verify_commit_message_file() {
  local message_file first_line pattern
  message_file="$1"
  first_line="$(head -n 1 "$message_file")"
  pattern='^(feat|fix|docs|build|ci|style|perf|test|refactor|chore)(\([a-z0-9][a-z0-9._/-]*\))?(!)?: .+'

  if [[ "$first_line" =~ $pattern ]]; then
    pass "Commit message follows Conventional Commits."
    return 0
  fi

  fail "Invalid commit message: '$first_line'"
  fail "Use: <type>(optional-scope): <description>"
  fail "Types: feat, fix, docs, build, ci, style, perf, test, refactor, chore"
  return 1
}

