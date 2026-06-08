#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT_DIR/BDD Studio.xcodeproj"
SCHEME="BDD Studio"
ARCHIVE_PATH="$ROOT_DIR/build/BDD Studio.xcarchive"

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

[[ "$(uname -s)" == "Darwin" ]] || die "BDD Studio packaging requires macOS; this host is $(uname -s)."
command -v xcodebuild >/dev/null 2>&1 || die "xcodebuild was not found. Install Xcode 15.0 or later and make sure xcodebuild is on PATH."

mkdir -p "$ROOT_DIR/build"
exec xcodebuild archive -project "$PROJECT" -scheme "$SCHEME" -destination 'platform=macOS' -archivePath "$ARCHIVE_PATH" "$@"
