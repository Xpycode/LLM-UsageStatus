# Independent Claude snapshot review

12 December 2026 · Task 3.2 · Reviewed `0eebc16..eb0f8a3`, including all 10 additions among 48 changed files. This covers the Wave 2 checkpoint. The coordinator owns the separate packaged integration review and validation of fixes.

## Findings sent to the coordinator

1. **High — transcript counts can terminate the HUD.** In `ClaudeLogAggregator.swift`, the existing integer parser accepts a nonnegative Int up to Int.max. Adding counts per line, across sessions or across categories in `ClaudeTokenTotals.totalTokens` can overflow. One recent assistant record with Int.max input and one output token reaches the last case while building the fallback glance. Return an unavailable result on overflow and exercise each accumulation boundary with synthetic data. This risk predates the cutover and affects users falling back to logs.
2. **Medium — the estimate label is missing from the hover summary.** In `UsageStatusView.swift`, `tooltip(_:)` uses the bare glance text for Claude transcript totals. The visible badge and individual tooltip rows carry the label, but the first line also feeds the accessibility hint. Include the estimate label for that line and check the reported and waiting cases remain unmarked.

These findings are based on code inspection. See the [execution log](IMPLEMENTATION_PLAN.md#execution-log) for the coordinator's disposition and subsequent validation.

## Review evidence

- The retired credential reader, OAuth service, retries and Xcode references are gone. Searching production sources for the five retired identifiers in task 2.1 returned zero matches. The remaining URLSession usage belongs to Codex. The Claude provider has no CLI launch, configuration writer or network client.
- Panel open, settings changes, newly enabled providers and deadline refreshes select enabled stores. The app still seeds its own shared display cache at startup. Disabling Claude prevents new provider refreshes. A refresh already underway can finish, and independent capture runs under Claude Code.
- The reader opens nonblocking descriptors with O_NOFOLLOW_ANY, checks regular-file type, bounds reads to 1 MiB plus one overflow byte and rechecks size and modification time. It validates each window independently and chooses one file, explicit capture first. Unrelated JSON fields stay out of normalized state, cache and history.
- The helper limits input, reconstructs numeric fields, suppresses diagnostics and publishes a private temporary file by rename under a directory lock. Help distinguishes standalone output from silent copying of an existing renderer's saved input, explains removal and precedence, and warns about Nudge's full payload and idle rewrites. The helper is bundled as a resource. The app never installs it.
- Rendering filters deadlines, meters and headlines on the ticking clock, including the hover and accessibility data. The scheduler uses the underlying deadlines and records a renewal only when a refresh starts. File writes trigger no observation. History separates observation time from file time, uses unknown identity and omits retained values from failed observations.
- Legacy endpoint, Fable and obsolete local sign-in data remain decodable for history and cannot seed the production Claude store. Damaged cache entries are isolated by provider. A missing installation clears the Claude seed. Empty data, errors, transcript estimates and stale recovery have separate paths. Codex and Vibe service code is unchanged and the cache policy is enabled only for Claude.
- Reviewed the generated project, fixtures, offline checks, Help, README, change log, provider instructions, specification, decisions and tracking changes. Both `git diff --check` and `git diff --check 0eebc16..eb0f8a3` passed. No builds, app launches, tests or live account reads were performed by this reviewer. E2 and E3 require separate evidence.
