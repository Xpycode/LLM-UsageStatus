#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=$(mktemp -d /private/tmp/llm-provider-check.XXXXXX)
trap 'rm -rf "$work"' EXIT
export HOME="$work" TMPDIR="$work"
# UsagePreferences depends on the shared preference keys declared by Vibe.
swiftc -swift-version 6 -parse-as-library -D PROVIDER_CHECK -module-cache-path "$work/cache" \
  01_Project/Sources/Shared/Models/{UsageHistoryContext,ProviderModels}.swift \
  01_Project/Sources/Shared/Services/Claude/{ClaudeStatusSnapshot,ClaudeLogAggregator,ClaudeUsageProvider}.swift \
  01_Project/Sources/Shared/Services/Vibe/*.swift \
  01_Project/Sources/Features/UsageStatus/{UsageHistory,UsageStore,SectionStateCache,UsagePreferences}.swift \
  01_Project/Tests/Shared/Services/Claude/ClaudeUsageProviderTests.swift \
  scripts/checks/ClaudeProviderCheck.swift -o "$work/check"
"$work/check"
