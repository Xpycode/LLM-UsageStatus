#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
check_dir=$(mktemp -d /tmp/llm-credit-check.XXXXXX)
trap 'rm -rf "$check_dir"' EXIT
swiftc -parse-as-library -module-cache-path "$check_dir/cache" \
  01_Project/Sources/Shared/Models/UsageSnapshot.swift \
  01_Project/Sources/Shared/Models/UsageHistoryContext.swift \
  01_Project/Sources/Shared/Models/ProviderModels.swift \
  01_Project/Sources/Shared/Services/CodexCreditHistory.swift \
  scripts/checks/CodexCreditHistoryCheck.swift -o "$check_dir/check"
"$check_dir/check"
