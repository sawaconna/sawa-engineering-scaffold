#!/usr/bin/env bash

sync_assets() {
  local mode="$1" source_root="$2" target_root="$3"
  local manifest="$target_root/.sawa-scaffold-manifest"
  local previous_manifest="$target_root/.sawa-scaffold-manifest.previous"
  local source_version target_version target source mode_bits source_hash target_hash recorded_hash
  local copied=0 updated=0 preserved=0 current=0

  source_version="$(head -n 1 "$source_root/VERSION")"
  target_version="$(installed_version "$target_root")"
  printf 'Engineering Scaffold: %s %s -> %s\n' "$mode" "$target_version" "$source_version"

  if [[ -f "$manifest" ]]; then
    cp "$manifest" "$previous_manifest"
  else
    : > "$previous_manifest"
  fi
  : > "$manifest"

  while IFS='|' read -r target source mode_bits; do
    [[ -n "$target" ]] || continue
    source_hash="$(file_hash "$source_root/$source")"
    recorded_hash="$(manifest_hash "$previous_manifest" "$target")"

    if [[ ! -e "$target_root/$target" ]]; then
      install_asset "$source_root/$source" "$target_root/$target" "$mode_bits"
      printf 'ADD   %s\n' "$target"
      copied=$((copied + 1))
    else
      target_hash="$(file_hash "$target_root/$target")"
      if [[ "$target_hash" == "$source_hash" ]]; then
        current=$((current + 1))
      else
        printf 'OUTDATED %s\n' "$target"
        if [[ -n "$recorded_hash" && "$target_hash" == "$recorded_hash" ]] || legacy_v1_hash_matches "$target" "$target_hash"; then
          install_asset "$source_root/$source" "$target_root/$target" "$mode_bits"
          printf 'UPDATE %s\n' "$target"
          updated=$((updated + 1))
        else
          printf 'KEEP  %s (project customization detected)\n' "$target"
          if [[ -n "$recorded_hash" ]]; then
            printf '%s|%s\n' "$recorded_hash" "$target" >> "$manifest"
          fi
          preserved=$((preserved + 1))
          continue
        fi
      fi
    fi
    printf '%s|%s\n' "$source_hash" "$target" >> "$manifest"
  done <<'ASSETS'
.githooks/commit-msg|.githooks/commit-msg|755
.githooks/pre-commit|.githooks/pre-commit|755
.githooks/pre-push|.githooks/pre-push|755
scripts/adopt.sh|scripts/adopt.sh|755
scripts/bootstrap.sh|scripts/bootstrap.sh|755
scripts/doctor.sh|scripts/doctor.sh|755
scripts/update.sh|scripts/update.sh|755
scripts/git/setup-git.sh|scripts/git/setup-git.sh|755
scripts/git/verify-git.sh|scripts/git/verify-git.sh|755
scripts/lib/common.sh|scripts/lib/common.sh|644
scripts/lib/sync.sh|scripts/lib/sync.sh|644
scaffold.config|scaffold.config|644
PROJECT_RULES.md|PROJECT_RULES.md|644
CONTRIBUTING.md|CONTRIBUTING.md|644
.github/pull_request_template.md|templates/pull_request_template.md|644
ASSETS

  merge_line "$target_root/.gitattributes" '*.sh text eol=lf'
  merge_line "$target_root/.gitattributes" '.githooks/* text eol=lf'
  merge_line "$target_root/.gitignore" 'node_modules/'
  merge_line "$target_root/.gitignore" '.env'
  merge_line "$target_root/.gitignore" '.env.*'
  merge_line "$target_root/.gitignore" '!.env.example'
  merge_line "$target_root/.gitignore" '.vercel/'
  merge_line "$target_root/.gitignore" 'dist/'
  merge_line "$target_root/.gitignore" 'coverage/'

  printf '%s\n' "$source_version" > "$target_root/.sawa-scaffold-version"
  rm -f "$previous_manifest"
  printf 'SUMMARY added=%s updated=%s current=%s preserved=%s version=%s\n' \
    "$copied" "$updated" "$current" "$preserved" "$source_version"
}

installed_version() {
  local target_root="$1"
  if [[ -f "$target_root/.sawa-scaffold-version" ]]; then
    head -n 1 "$target_root/.sawa-scaffold-version"
  elif [[ -f "$target_root/scripts/bootstrap.sh" ]]; then
    printf '1.0.0 (inferred)\n'
  else
    printf 'not installed\n'
  fi
}

verify_target_repository() {
  local source_root="$1" target_root="$2" root root_raw origin branch
  # shellcheck disable=SC1090
  source "$source_root/scaffold.config"
  root_raw="$(git -C "$target_root" rev-parse --show-toplevel 2>/dev/null || true)"
  root="$(cd "$root_raw" 2>/dev/null && pwd || true)"
  if [[ "$root" != "$target_root" ]]; then
    printf 'FAIL  Target must be a Git repository root: %s\n' "$target_root" >&2
    return 1
  fi
  origin="$(git -C "$target_root" remote get-url origin 2>/dev/null || true)"
  if [[ ! "$origin" =~ ^git@github\.com:${GITHUB_OWNER}/[^/]+(\.git)?$ ]] &&
     [[ ! "$origin" =~ ^https://github\.com/${GITHUB_OWNER}/[^/]+(\.git)?$ ]]; then
    printf 'FAIL  Target origin must belong to github.com/%s (found %s).\n' \
      "$GITHUB_OWNER" "${origin:-unset}" >&2
    return 1
  fi
  branch="$(git -C "$target_root" symbolic-ref --quiet --short HEAD 2>/dev/null || true)"
  case "$branch" in
    feature/*|bugfix/*|hotfix/*|release/*) ;;
    *)
      printf 'FAIL  Adopt or update from an allowed working branch (found %s).\n' \
        "${branch:-detached HEAD}" >&2
      return 1
      ;;
  esac
  printf 'PASS  Target repository, origin, and branch verified.\n'
}

file_hash() {
  git hash-object --no-filters "$1"
}

manifest_hash() {
  local manifest="$1" path="$2" line
  while IFS='|' read -r hash manifest_path; do
    if [[ "$manifest_path" == "$path" ]]; then
      printf '%s\n' "$hash"
      return 0
    fi
  done < "$manifest"
  return 0
}

legacy_v1_hash_matches() {
  local path="$1" hash="$2" expected=""
  case "$path" in
    .githooks/commit-msg) expected='67bcb76a8aaac81a8d09eba20241b699818a1b7d|2eee1052e04ca77668a70b3d6bd907f5307759f7' ;;
    .githooks/pre-commit) expected='7283804cfa7d8e453a174c854fcc871b90ed9d74|3e512ea17b2cf77aa406e137576ec558a68fc6f5' ;;
    .githooks/pre-push) expected='095d809326ed7fda7954ec2ae4f2e12f212c2ede|f1db742334714f451490a6a1cd1e77666feb4817' ;;
    scripts/bootstrap.sh) expected='851d7b143abeb45a75063e809faf7ab3823889b3|dc47c146402c6d32bd6d30f43fa0ad92e7c2d564' ;;
    scripts/doctor.sh) expected='67d2e925b8667d3efb292b64e547a921368cc80a|23667052fe478e4bc16f5216f439d57e35b47d74' ;;
    scripts/git/setup-git.sh) expected='341a9cf04dd1ccaf599eff4a4be076b22f7b251c|858a48d3f5832d6fb219dc7c28d4612f3d799077' ;;
    scripts/git/verify-git.sh) expected='3747aedd57a60905ff4aa1d268d65b9c2da7a085|45a71998af0618c4d7f5a3884150fee8ce21ef72' ;;
    scripts/lib/common.sh) expected='c7d5d13e869815dcdf1e999ebf6ea5b8ae2306da|11cf88cd3494439c8e00529f47467162584b109b' ;;
    PROJECT_RULES.md) expected='1067d579ad2accabcdeb5911988dff2aa3f7a9dd|e9ac980540a9372c1dff69900d43b0769410d85e' ;;
    CONTRIBUTING.md) expected='8dc354a7a33bb6a6f5d5d23e5e8303edd18ca752|93a0acb480e956c0f37dc51ea3f51be7375b2287' ;;
    .github/pull_request_template.md) expected='4bef21bd1a16cfa3c639548593296fe6f53aa410|74c8e788244608a12e2e589a4bdd081d9b79c953' ;;
  esac
  [[ "|$expected|" == *"|$hash|"* ]]
}

install_asset() {
  local source="$1" target="$2" mode_bits="$3"
  mkdir -p "${target%/*}"
  cp "$source" "$target"
  chmod "$mode_bits" "$target"
}

merge_line() {
  local file="$1" line="$2"
  mkdir -p "${file%/*}"
  touch "$file"
  if ! grep -Fqx "$line" "$file"; then
    printf '%s\n' "$line" >> "$file"
    printf 'MERGE %s: %s\n' "${file##*/}" "$line"
  fi
}
