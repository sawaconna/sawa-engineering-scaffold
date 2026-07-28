#!/usr/bin/env bash

# Shared, sourceable policy helpers. Keep this file free of operational side effects.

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

load_scaffold_config() {
  local root config required
  root="$(require_git_repository)" || return 1
  config="${SAWA_SCAFFOLD_CONFIG:-$root/scaffold.config}"
  if [[ ! -f "$config" ]]; then
    fail "Missing scaffold configuration: $config"
    return 1
  fi

  # shellcheck disable=SC1090
  source "$config"
  for required in GITHUB_OWNER DEFAULT_BRANCH STAGING_BRANCH EXPECTED_GIT_NAME EXPECTED_GIT_EMAIL; do
    if [[ -z "${!required:-}" ]]; then
      fail "Missing required scaffold.config value: $required"
      return 1
    fi
  done
}

scaffold_version() {
  local root
  root="$(require_git_repository)" || return 1
  if [[ -f "$root/.sawa-scaffold-version" ]]; then
    head -n 1 "$root/.sawa-scaffold-version"
  elif [[ -f "$root/VERSION" ]]; then
    head -n 1 "$root/VERSION"
  else
    printf '1.0.0 (unversioned)\n'
  fi
}

verify_git_identity() {
  local name email failed=0
  name="$(git config --local --get user.name 2>/dev/null || true)"
  email="$(git config --local --get user.email 2>/dev/null || true)"

  if [[ "$name" == "$EXPECTED_GIT_NAME" ]]; then
    pass "Git Identity: user.name=$EXPECTED_GIT_NAME"
  else
    fail "Git Identity: user.name must be '$EXPECTED_GIT_NAME' (found '${name:-unset}')."
    failed=1
  fi

  if [[ "$email" == "$EXPECTED_GIT_EMAIL" ]]; then
    pass "Git Identity: user.email=$EXPECTED_GIT_EMAIL"
  else
    fail "Git Identity: user.email must be '$EXPECTED_GIT_EMAIL' (found '${email:-unset}')."
    failed=1
  fi

  return "$failed"
}

verify_origin() {
  local origin
  origin="$(git remote get-url origin 2>/dev/null || true)"
  if [[ "$origin" =~ ^git@github\.com:${GITHUB_OWNER}/[^/]+(\.git)?$ ]] ||
     [[ "$origin" =~ ^https://github\.com/${GITHUB_OWNER}/[^/]+(\.git)?$ ]]; then
    pass "Repository Status: origin belongs to github.com/$GITHUB_OWNER ($origin)."
    return 0
  fi

  fail "Repository Status: origin must belong to github.com/$GITHUB_OWNER (found '${origin:-unset}')."
  return 1
}

current_branch() {
  git symbolic-ref --quiet --short HEAD 2>/dev/null || true
}

verify_branch() {
  local branch
  branch="$(current_branch)"

  if [[ -z "$branch" ]]; then
    fail "Branch: detached HEAD is not allowed."
    return 1
  fi

  case "$branch" in
    feature/*|bugfix/*|hotfix/*|release/*)
      pass "Branch: '$branch' follows SAWA policy."
      return 0
      ;;
    "$DEFAULT_BRANCH"|"$STAGING_BRANCH")
      fail "Branch: direct commits and pushes on protected branch '$branch' are not allowed."
      return 1
      ;;
    *)
      fail "Branch: '$branch' must use feature/, bugfix/, hotfix/, or release/."
      return 1
      ;;
  esac
}

verify_gh_auth() {
  local account
  if ! command -v gh >/dev/null 2>&1; then
    fail "GitHub Authentication: GitHub CLI (gh) is required."
    return 1
  fi

  if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    fail "GitHub Authentication: not authenticated to github.com."
    return 1
  fi

  account="$(gh api user --jq .login 2>/dev/null || true)"
  if [[ "$account" == "$GITHUB_OWNER" ]]; then
    pass "GitHub Authentication: authenticated as $GITHUB_OWNER."
    return 0
  fi

  fail "GitHub Authentication: expected '$GITHUB_OWNER' (found '${account:-unknown}')."
  return 1
}

verify_hooks() {
  local root hooks_path hook failed=0
  root="$(require_git_repository)" || return 1
  hooks_path="$(git config --local --get core.hooksPath 2>/dev/null || true)"
  if [[ "$hooks_path" != ".githooks" ]]; then
    fail "Hooks: core.hooksPath must be .githooks (found '${hooks_path:-unset}')."
    return 1
  fi

  for hook in pre-commit pre-push commit-msg; do
    if [[ -f "$root/.githooks/$hook" && -x "$root/.githooks/$hook" ]]; then
      pass "Hooks: $hook is installed and executable."
    else
      fail "Hooks: $hook is missing or not executable."
      failed=1
    fi
  done
  return "$failed"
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

load_scaffold_config
