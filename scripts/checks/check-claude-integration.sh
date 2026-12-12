#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
app="${1:-01_Project/build/UsageHUD/Build/Products/Debug/LLM-UsageStatus.app}"
resources="$app/Contents/Resources"
helper="$resources/capture.sh"
help="$resources/help-claude-code.md"
cmp 01_Project/Resources/ClaudeStatus/capture.sh "$helper"
cmp 01_Project/Resources/Help/help-claude-code.md "$help"
grep -Fq "/Applications/$(basename "$app")/Contents/Resources/capture.sh" "$help"

work=$(mktemp -d /private/tmp/llm-integration.XXXXXX)
trap 'rm -rf "$work"' EXIT
export HOME="$work/Test Home" TMPDIR="$work"
mkdir "$HOME"
swiftc -swift-version 6 -parse-as-library -module-cache-path "$work/cache" \
  01_Project/Sources/Shared/Models/{UsageHistoryContext,ProviderModels}.swift \
  01_Project/Sources/Shared/Services/Claude/{ClaudeStatusSnapshot,ClaudeLogAggregator,ClaudeUsageProvider}.swift \
  01_Project/Sources/Features/UsageStatus/{UsageHistory,UsageStore,SectionStateCache}.swift \
  scripts/checks/ClaudeIntegrationCheck.swift -o "$work/check"

now=$(date +%s)
printf '{"private":"SENTINEL","rate_limits":{"five_hour":{"used_percentage":20,"resets_at":%s},"seven_day":{"used_percentage":65,"resets_at":%s}}}' \
  "$((now + 3600))" "$((now + 432000))" | /bin/sh "$helper" >"$work/output"
printf 'Claude Code\n' | cmp - "$work/output"
"$work/check" "$HOME" "$now"
