#!/usr/bin/env bash
set -euo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]}"
SCRIPT_DIR="$(cd "${SCRIPT_PATH%/*}" && pwd)"
SOURCE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/lib/sync.sh"

TARGET_ROOT="${1:-$(pwd)}"
TARGET_ROOT="$(cd "$TARGET_ROOT" && pwd)"

verify_target_repository "$SOURCE_ROOT" "$TARGET_ROOT"
sync_assets "adopt" "$SOURCE_ROOT" "$TARGET_ROOT"
(cd "$TARGET_ROOT" && ./scripts/git/setup-git.sh)
printf 'PASS  Scaffold adoption complete. Review preserved files and run scripts/doctor.sh.\n'
