#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d /private/tmp/llm-snapshot-check.XXXXXX)
trap 'rm -rf "$work"' EXIT
export HOME="$work" TMPDIR="$work"
swiftc -swift-version 6 -parse-as-library -D SNAPSHOT_CHECK -module-cache-path "$work/cache" \
  01_Project/Sources/Shared/Services/Claude/ClaudeStatusSnapshot.swift \
  01_Project/Tests/Shared/Services/Claude/ClaudeStatusSnapshotTests.swift \
  scripts/checks/ClaudeSnapshotCheck.swift -o "$work/check"
"$work/check"
