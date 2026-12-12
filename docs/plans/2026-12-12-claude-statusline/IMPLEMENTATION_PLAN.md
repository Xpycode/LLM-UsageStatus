# Claude usage without Keychain prompts

**Proposed for 0.5.0 · 12 December 2026 · Complete · archived in place · unreleased**

**Progress** 7/7 tasks complete across three waves. E1–E3 accepted. This dated folder retains the plan and independent review. This file owns execution status and evidence.

## Goal and user journey

After Claude Code replies, open the HUD. See the last reported 5-hour and 7-day allowances with their own countdowns, without giving LLM Usage Status access to the Claude credential. On this Mac, Nudge already saves both figures. No setup or change to the terminal status line is needed here.

For someone without Nudge, offer a small optional capture script that can run alongside their status line. Without either source the section still works with labeled local estimates. Keep Codex, Vibe, the global shortcut and existing refresh triggers unchanged.

**Implemented decision.** Retire the Claude OAuth reader completely, including retries. This eliminates the HUD's Claude Keychain requests even when files are absent or damaged. It also removes independent server refresh and the Fable gauge. Other devices' activity may be missing until Claude Code receives another response. Users who previously got gauges from OAuth alone will need the optional setup. Explain that change before release. Keeping the endpoint as an automatic fallback would reintroduce the original problem.

## Evidence and scope

- [Current HUD specification](../../../specs/multi-provider-usage-hud.md) and [recorded decisions](../../decisions.md) describe OAuth first, local logs second and the Fable gauge. This proposal changes that Claude-specific contract. Preserve the existing Provider interface, estimate labels, display-only policy and 30-day history.
- Local read-only inspection on 12 December found Claude Code 2.1.346 with a Nudge status line script configured with a 15-second timer. It saves the complete input at `/Users/sim/Library/Application Support/Nudge/claude-status.json` and chains the previous script. Both expected windows were present. This is an observed third-party file layout, with no stability guarantee. Never copy a real payload into fixtures.
- [Anthropic's status line reference](https://code.claude.com/docs/en/statusline) documents JSON on standard input, visible output on standard output, percentages used and Unix reset seconds. Eligible subscriber data can appear after the first response. Either window can be missing. Timers, mode changes and resets also rerun the script, and a new run may interrupt the previous one. There is no documented Fable field or server measurement timestamp for these windows.
- [Apple's Keychain permissions](https://support.apple.com/en-gb/guide/mac-help/kychn002/26/mac/26) describe persistent access. The original prompt's recurrence remains undiagnosed. No password collection, Accessibility, dialog automation, permission changes or Claude sign-in repair. [Anthropic's credential guidance](https://code.claude.com/docs/en/legal-and-compliance) also favors keeping subscription credentials within Claude Code.
- Waves 1, 2 and 3 authorized separately. No live configuration edits, new provider, background daemon, polling, multi-account reconciliation, publication or release version change. No automatic Claude invocation. The promise covers this app's Claude requests only.

## Acceptance examples

| Given and action | Observable result |
|---|---|
| A synthetic snapshot reports 20% and 65% used, then the panel opens | 80% and 35% left, correct countdowns, clear snapshot label, no Fable or sign-in advice |
| Nudge overwrites the same values every 15 seconds | The save time may change. The UI never claims a new server reading. No extra refresh or history event is triggered by the write |
| The 5-hour deadline passes while the HUD stays open | That gauge disappears even during a slow or failed refresh. The valid weekly gauge remains. Never infer 100% left |
| A new session starts with no limits, or both windows expire | No fabricated allowance. Explain that limits are unavailable and show estimated transcript totals when available. With neither CLI evidence nor logs, show not detected |
| A 0.4.0 user upgrades with cached OAuth and Fable data | No flash of the old gauges or sign-in hint. Past history stays readable. Disabled Claude causes no provider reads or capture setup by the HUD |
| A standalone user adds capture and later removes it | Original terminal output survives capture errors and removal. Only selected numeric fields reach the private snapshot. No Nudge dependency |

## Interfaces

1. Resolve the current user's Application Support directory at runtime. Candidate files are `LLM-UsageStatus/claude-status.json` (explicit standalone setup) then `Nudge/claude-status.json`. Use the first with any valid active window. Never merge files, accounts or old partial windows. Document precedence and removal of the standalone file to return to Nudge. Read only on existing enabled refreshes. Use injected directories and clock in tests.
2. Both inputs use `rate_limits.{five_hour,seven_day}.{used_percentage,resets_at}`. Example fixture at Unix time 1800000000 follows. The standalone script writes only this subset. Accept extra fields from Nudge but never retain or log them.

   ```json
   {"rate_limits":{"five_hour":{"used_percentage":20,"resets_at":1800003600},"seven_day":{"used_percentage":65,"resets_at":1800432000}}}
   ```

3. Require finite numeric percentages in 0…100 and plausible future epoch seconds for that window. Reject booleans, strings, millisecond dates and expired values per window. Normalize used to 0…1 once. Treat file modification time as local save time only. Reject impossible future file dates. Use a bounded regular-file read with no symlink or FIFO traversal, off the main actor.
4. Use `.claudeStatusLine` as history source with unknown identity. Keep `.claudeEndpoint` and old note decoding for persisted records. Observation time remains HUD refresh time. Never store raw JSON, paths, account IDs, messages or tokens. Keep one observation per existing refresh, including unchanged values.
5. For missing or empty data try the next candidate, then local logs. On unreadable or corrupt input try the other candidate and logs before reporting failure. Distinguish an I/O failure from an absent CLI. Retain only unexpired snapshot values marked stale on failure. Never treat a retained display as a fresh history success. When no windows survive, show a waiting hint if there is evidence of Claude, otherwise the existing absent state.

## Execution and validation

Paths below are repository-relative for maintainers. S denotes `01_Project/Sources`, T denotes `01_Project/Tests`, C denotes `Shared/Services/Claude`, U denotes `Features/UsageStatus`. Each task owns its listed files exclusively. The coordinator owns project generation, shared build directories, CI wiring, tracking, Git and evidence integration. Integrate and validate prerequisites before dispatch. Use isolated synthetic homes and data throughout.

Run these commands from the repository root during execution. Commands referencing new scripts become available in their owning tasks. Read the master testing guide before validation.

```sh
# A — new offline checks
bash scripts/checks/check-claude-snapshot.sh
bash scripts/checks/check-claude-capture.sh
# B — existing regression checks
bash scripts/checks/check-usage-history.sh
bash scripts/checks/check-codex-credit-history.sh
# C — coordinator only, compile app and tests without launching the host
(cd 01_Project && xcodegen generate && xcodebuild -project LLM-UsageStatus.xcodeproj -scheme LLM-UsageStatus -configuration Debug -destination 'platform=macOS' -derivedDataPath build/UsageHUD build && xcodebuild -project LLM-UsageStatus.xcodeproj -scheme LLM-UsageStatus -configuration Debug -destination 'platform=macOS' -derivedDataPath build/UsageHUD build-for-testing)
# D — documentation and patch hygiene
jq empty 01_Project/Resources/Help/help-manifest.json
git diff --check
```

### Wave 1 — independent contracts and proofs

- [x] **1.1 Read both snapshot formats.** Depends on none. External gates none.
  - Own S/C/ClaudeStatusSnapshot.swift, T/C/ClaudeStatusSnapshotTests.swift, scripts/checks/ClaudeSnapshotCheck.swift and check-claude-snapshot.sh in the same directory.
  - Provide a standalone Foundation reader returning typed windows, save date and absence/invalid/read-error outcomes. Test the example, both paths, precedence, no merging, malformed sibling, bounds, 0/100, expiration, unrelated private keys, oversized files and unsafe file types.
  - Pass A snapshot command against temporary fixtures. No dependency on provider models or the capture script.
- [x] **1.2 Prove standalone capture without Nudge.** Depends on none. External gates none.
  - Own 01_Project/Resources/ClaudeStatus/capture.sh and scripts/checks/check-claude-capture.sh. Use system shell and /usr/bin/jq on supported macOS, invoked through /bin/sh from the app resources. No app launch. Delegate installation choices to the user. Never modify settings automatically.
  - Limit the experiment to one standalone invocation and one existing script that already holds its input. Feed a copy to a silent capture call, guard a missing helper, preserve the original renderer and exit behavior. Provide minimal visible output for standalone use. No evaluation of user commands. Use private directory permissions, unique same-directory temporary files, mode 0600, atomic rename, bounded input and cleanup. No raw payload on disk or in diagnostics.
  - Pass A capture command with a disposable home, paths with spaces, missing helper, missing fields, denied writes, sentinel private fields, overlapping and interrupted runs. Compare original output byte for byte. If this requires a new executable target or automatic configuration changes, stop that branch and replan. Continue independent Nudge work.
- [x] **1.3 Protect history and cache compatibility.** Depends on none. External gates none.
  - Own S/Shared/Models/{UsageHistoryContext,ProviderModels}.swift, S/U/{UsageHistory,UsageStore,SectionStateCache}.swift, matching model/store/cache tests and scripts/checks/UsageHistoryCheck.swift plus its build script.
  - Add the source and compatible note handling, a time-filtered display projection and safe cache seeding. Suppress legacy Claude endpoint, unknown-source and obsolete advice on first paint without discarding other providers or old archives. Keep the unfiltered renewal trigger available. Test source transitions, unknown identity, reset boundaries, unchanged refreshes, failure and recovery with synthetic version 1 archives.
  - Pass B and coordinator C. Existing callers still compile before cutover.

### Wave 2 — provider cutover and public instructions

- [x] **2.1 Deliver the Nudge-to-HUD journey.** Depends on 1.1 and 1.3. External gate E1 for the proposed caption placement only.
  - Own S/C/ClaudeUsageProvider.swift, ClaudeTokenProvider.swift and ClaudeOAuthUsageService.swift, S/U/Views/UsageStatusView.swift, T/C provider and OAuth tests, T/U/SectionFixture*.swift, scripts/checks/ClaudeProviderCheck.swift and scripts/checks/check-claude-provider.sh. Coordinator enables `usesClaudeSnapshots` for the Claude store in S/App/AppDelegate.swift at cutover. Keep default construction working for other providers. Replace OAuth-specific tests with snapshot and fallback cases. Delete the credential and endpoint implementations once callers migrate in this task.
  - Reuse the two headline gauges, existing deadlines and log aggregation. Apply the projection to collapsed, expanded, hover and accessibility output, including while loading. Keep one renewal refresh per deadline. Replace sign-in guidance with accurate local fallback copy. Test unavailable, expired, disabled and recovery paths across restart. Keep generic sub-meter decoding for historical data.
  - Pass A snapshot, B and C. Verify zero matches for `rg -n 'SecItemCopyMatching|Claude Code-credentials|api.anthropic.com|ClaudeTokenProvider|ClaudeOAuthUsageService' 01_Project/Sources`. Run `bash scripts/checks/check-claude-provider.sh` against the production provider with synthetic files. E2 covers hosted assertions.
- [x] **2.2 Document setup, trade-offs and rollback.** Depends on 1.2. External gates none.
  - Own README.md, CHANGELOG.md (unreleased), 01_Project/Resources/Help/help-*.md, specs/multi-provider-usage-hud.md, docs/decisions.md and matching durable provider facts in AGENTS.md and CLAUDE.md outside managed blocks.
  - Document automatic Nudge reads, optional standalone setup with and without an existing renderer, path quoting, backup and undo, stale file removal, and cleanup when disabling capture. Disabling the HUD provider cannot stop an independently configured script. Explain missing windows, idle refresh, other devices, local estimates, privacy and Fable loss. Retire inaccurate screenshots and sign-in instructions. Keep historical records intact.
  - Pass D and replay the documented examples with A capture in a synthetic home. Verify all Help links and displayed folder paths.

### Wave 3 — independent integration and review

- [x] **3.1 Verify the packaged flow.** Depends on 2.1 and 2.2. External gates none for offline integration.
  - Coordinator owns .github/workflows/ci.yml, scripts/checks/check-claude-integration.sh, its ClaudeIntegrationCheck.swift fixture and build products. Wire A, the provider check and the integrated fixture check into CI after building the app at the expected path. Locate the built resource, feed synthetic Claude input into the bundled script, read the output through the production provider and check normalized display and persisted history. Repeat with Nudge only, neither file, deadline crossing and a restored 0.4 cache. Check the installed resource path against Help.
  - Pass A–D and `bash scripts/checks/check-claude-integration.sh` after C. Keep signed release packaging outside this plan.
- [x] **3.2 Review privacy and regressions independently.** Depends on 2.1 and 2.2. External gates none.
  - Own only the review record beside this plan. Inspect the integrated source and instructions read-only. Check disabled behavior, no credential/Claude network path, data minimization, hostile files, CLI coexistence, refresh semantics, cache migration, fallback and preserved Codex/Vibe behavior.
  - Run `git diff --check` and inspect the complete change against the recorded execution baseline including new files. Return findings to owners, then repeat affected A–D checks. Coordinator reviews 3.1 wiring separately before acceptance.

## External acceptance

- **E1 · UI placement confirmed 2026-12-12.** The user selected the inline caption in ProviderSectionView.sectionContent immediately below the headline group (currently UsageStatusView.swift lines 137–145), plus replacement of the expanded refresh text around line 198. Example “Claude snapshot · saved 14:32” with an unambiguous date for older days. Use existing text styles, no new control.
- **E2 · Hosted regression suite.** After 3.1, use the macOS CI test job on the exact candidate when authorized and available. Require passing XCTest including provider, cache and render tests. Record the run and result. The host launches the app and registers a global shortcut. No local hosted test on the user's desktop. Compilation alone leaves this gate open.
- **E3 · Product acceptance.** After 3.1, use the Atlas skill and the fresh LLM-UsageStatus build in the hidden helper with synthetic data only. Compare automatic Nudge, standalone and no-data flows, hover, collapsed/expanded, reset while open, disabled state, upgrade and recovery. Confirm no Claude authorization prompt and no disruption to other sections. Retain screenshots, clean up and record evidence. For live interoperability have the user confirm one ordinary Claude exchange followed by reopening the HUD, with their original status line intact and values matching. Never request credentials or raw session data. Record live and synthetic outcomes separately.

E2 and E3 can proceed independently. Pending checks block their claims and overall acceptance only. No release, live setup or push is authorized by planning.

## Blocked tasks and operational learnings

- 1.1 uses `ClaudeStatusSnapshotReader(applicationSupport:).read(now:)` asynchronously. Results distinguish absent, empty, invalid, read error and snapshot. Use a physical temporary root for fixtures. Foundation can abbreviate `/private/tmp` to a symlink which the reader intentionally rejects. Both adapters cap input at 1 MiB and allow five minutes of clock skew.
- 1.2 uses `/bin/sh "$helper" --silent` for existing renderers. Only pass a copy of the input, guard helper readability and tolerate failure. Without the flag it prints “Claude Code”. The generated app puts the file at `Contents/Resources/capture.sh`.
- 2.1 enabled the 1.3 snapshot policy for Claude only. Use `store.displaySection(at: now)` for rendering and the original `store.section` for deadline scheduling. Use `.claudeLimitsUnavailable` for new local fallback notes. Keep the saved time distinct from history observation time.

## Execution log

| Wave and tasks | Assignment or serial reason | Validation and evidence | Commit or exception | Next action or stop reason |
|---|---|---|---|---|
| 1.1 | Fresh reader agent | A snapshot passed including unsafe files, partial windows, bounds and precedence. Review added post-read descriptor checks for changes in size or modification time. Concurrent in-place rewrite was not simulated. | e0aa7a4 | Ready for 2.1 |
| 1.2 | Fresh capture agent | A capture passed, including original output, cancellation, delayed FIFO writer and overlapping writes. A late writer initially overwrote newer data. Require a directory lock and compare creation times before rename. | e0aa7a4 | Ready for 2.2. Verify system tools on macOS 15 in CI |
| 1.3 | Fresh compatibility agent | Both B commands passed with new Swift 6 history cases. Legacy decoding, first paint, resets, stale display and recovery verified offline. | e0aa7a4 | Ready for 2.1 |
| 1 integration | Coordinator and independent reviewer | C passed with isolated derived data and cached packages. The bundled capture script matched source and fed both expected windows to the reader. D passed. [Session evidence](../../sessions/2026-12-12.md) | e0aa7a4 | User limited execution to Wave 1. E1–E3 open. |
| 2.1 | Fresh provider and fixture agents. Coordinator owned AppDelegate, HUD, caption tests and log-read failure correction after independent review. | A snapshot, B, C and offline provider passed. No source matches for retired credential or endpoint references. E1 confirmed. Atlas showed synthetic 80% and 35% left with one save caption in both views. [Evidence](../../sessions/2026-12-12.md#wave-2) | 4613890 | Ready for 3.1 and 3.2. E2 and E3 remain open. |
| 2.2 | Fresh documentation agent in parallel | D, A capture, all nine Help topics and links, setup and rollback replay in isolated home with spaces passed. | 4613890 | Stopped at requested Wave 2 boundary. No release. |
| 3.1 | Coordinator in parallel with 3.2 | A–D, provider and packaged integration passed. Compared bundled Help and script to source, checked installed path, legacy cache, both sources, display expiry, absence and decoded history. Reviewed CI order, paths and YAML locally. [Evidence](../../sessions/2026-12-12.md#wave-3) | d48ca32 | E2 requires authorized hosted CI on candidate. |
| 3.2 | Fresh independent [review](REVIEW.md) of 0eebc16..eb0f8a3. Coordinator fixed both findings. | Overflow regression failed before guard, then passed across categories, lines and files. Atlas confirmed estimated hover text and unmarked reported values. A–D and integration green after fixes. | d48ca32 | E3 partial. See [remaining acceptance](../../sessions/2026-12-12.md#resume-wave-3). |
| E2 | Coordinator, authorized feature branch push | [CI #58](https://github.com/Xpycode/LLM-UsageStatus/actions/runs/49033773937) passed on macOS 15 including packaged checks and 267 hosted tests with zero failures. | c2f290f | Passed |
| E3 | Coordinator, Atlas helper | [Upgrade and recovery](../../sessions/2026-12-12.md#acceptance) passed alongside previous visual checks. | d48ca32 source unchanged at c2f290f | Synthetic checks passed. Live acceptance recorded below. |
| E3 live | User acceptance on 12 December after launching the verified Wave 3 build | User confirmed the HUD works and supplied a screenshot showing both Claude windows, the local save caption and the other providers. [Live acceptance](../../sessions/2026-12-12.md#live-acceptance) | c2f290f candidate | Accepted. No release requested. |
