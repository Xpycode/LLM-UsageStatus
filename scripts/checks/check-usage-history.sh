#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
check_dir=$(mktemp -d /tmp/llm-history-check.XXXXXX)
trap 'rm -rf "$check_dir"' EXIT
swiftc -swift-version 6 -parse-as-library -module-cache-path "$check_dir/cache" \
  01_Project/Sources/Shared/Models/UsageHistoryContext.swift \
  01_Project/Sources/Shared/Models/ProviderModels.swift \
  01_Project/Sources/Features/UsageStatus/UsageHistory.swift \
  01_Project/Sources/Features/UsageStatus/UsageStore.swift \
  01_Project/Sources/Features/UsageStatus/SectionStateCache.swift \
  scripts/checks/UsageHistoryCheck.swift -o "$check_dir/check"
"$check_dir/check"
