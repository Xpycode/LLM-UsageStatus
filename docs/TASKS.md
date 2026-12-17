# TASKS

## Active plan

None.

## 0.5.1 review follow-up · 2026-12-17

- [x] Release blocker fixed. Disabling Claude during a transcript scan previously suppressed publication but still read a later snapshot. The HUD now cancels the refresh and checks cancellation during file access. The regression failed before the fix and passed afterward, including re-enabling Claude.
- [x] Help explains previous limits, the original save time, account uncertainty and clearing the cached display without removing history. Both bundles match the source topics.
- [x] Local validation. All 269 isolated XCTest cases and six offline checks passed. The original reproduction also passed 20 consecutive repeats. Debug, test compilation and universal Release builds passed. Packaged integration passed in both configurations.
- [x] Atlas ran all 269 prebuilt app-hosted tests with zero failures. The Debug build showed the revised Claude Code, Reading the Panel and Privacy topics. See the [validation evidence](sessions/2026-12-17.md#atlas-follow-up).
- [x] Developer ID-signed universal 0.5.1 (501) launched in Atlas. All nested signatures passed and Settings reported the expected version through accessibility. Atlas screenshot capture remained busy.

Local validation logs and products are under `/Users/sim/ProgrammingProjects/1-macOS/LLM-UsageStatus/01_Project/build/Fix051-1797514053972`. The isolated suite used the compiled test bundle and a separate defaults domain without starting the app delegate. The Debug and Release validation builds still identify as 0.5.0 (500).

## Previous releases

- [Claude usage without Keychain prompts](plans/2026-12-12-claude-statusline/IMPLEMENTATION_PLAN.md) — accepted 2026-12-12, 7/7 tasks and all three gates complete. Published in 0.5.0 on 2026-12-13.

- **Standalone release complete (2026-12-09):** **0.4.0 (400)** published: Codex collapsed-credit toggle/counters and all-provider 30-day history. Review, CI, signed/notarized universal artifact, Atlas smoke, GitHub/Sparkle/Homebrew/website checks and user-operated 0.3.0 → 0.4.0 update passed. Evidence: `docs/verification/2026-12-09-v0.4.0/publication.json`.

- **Plan (retired 2026-10-29):** `docs/plans/2026-10-29-multi-provider-hud/IMPLEMENTATION_PLAN.md` — **COMPLETE**: 17/17 code tasks, E1 passed, E2 passed (notarized 0.1.0, Apple verdict Accepted, stapled, spctl clean). It stays in place as the permanent execution record.
- **Plan (retired 2026-11-08):** `docs/plans/2026-11-06-settings-window/IMPLEMENTATION_PLAN.md` — **COMPLETE**: Settings window (launch at login, shortcut rebinding, About), 8/8 tasks (CI 204 green, 288f5ab), E1 passed. It stays in place as the permanent execution record.
- **Plan (retired 2026-11-10):** `docs/plans/2026-11-08-v0.2.0/IMPLEMENTATION_PLAN.md` — **COMPLETE**: 0.2.0 (layout-aware shortcut names, in-app Help, Send Feedback… / Leave a Tip), 11/11 tasks, E1–E5 passed; notarized DMG + detail page live. Follow-up 0.2.1 (app icon) shipped the same day, user acceptance passed. It stays in place as the permanent execution record.
- **Plan (retired 2026-11-12):** `docs/plans/2026-11-10-v0.2.2/IMPLEMENTATION_PLAN.md` — **COMPLETE**: 0.2.2 (202): Vibe totals fix (snapshot source, no double count, children fold), layout-aware shortcut refusals + AZERTY Settings key + ISO key, provider on/off in Settings, `SectionStateCache` logging. 8/8 tasks done; E1 passed 2026-11-11; E2 notarized and E3 published 2026-11-11; E4 installed 2026-11-12; provider toggles survive a relaunch (user, 2026-11-12). It stays in place as the permanent execution record.
- **Plan (retired 2026-11-15):** `docs/plans/2026-11-12-v0.3.0/IMPLEMENTATION_PLAN.md` — **COMPLETE**: 0.3.0 (300): Sparkle auto-updates (EdDSA-signed `appcast.xml` in this repo, Check for Updates…, Settings Updates section, inside-out signing), Claude 5-hour and 7-day as two headlines, Fable allowance, pace gauges with hover tips. 10/10 tasks; E0–E5 passed 2026-11-15 (notarized, GitHub Release, appcast, cask; in-app update 0.2.9 → 0.3.0 proven; installed). Website published and verified 2026-11-15 (App-Websites `93460c5`; `dl.php` serves the 0.3.0 DMG). D11 local-run proof → Backlog #19. It stays in place as the permanent execution record.

## Backlog

Retained for discoverability; items map into plan tasks (executed work tracks there).

1. Scaffold the XcodeGen app project → plan task 1.1.
2. Provider protocol + HUD layout → plan tasks 1.2, 2.1–2.2.
3. Codex provider port → plan tasks 1.3, 2.1.
4. Claude provider (OAuth endpoint + transcript fallback) → plan tasks 1.4, 2.2.
5. Vibe provider (journal aggregator + rate card) → plan tasks 1.5, 2.2.
6. Preference persistence + renewal timers → plan task 2.3.
7. Tests/fixtures → embedded in every task's backpressure; full pass in 3.2.
8. Distribution pipeline → plan tasks 3.1, E2.
9. **Claude OAuth primary path on this Mac** (2026-10-29, resolved same day): root cause chain
   complete. The `errSecParam` match-all failure was fixed with the match-one fallback (32d2d89);
   after the user answered the pending access prompts, the instrumented build (ce7349f) read the
   item, decoded the expected blob shape (`claudeAiOauth`/`mcpOAuth`), extracted
   `claudeAiOauth.accessToken`, and the usage endpoint returned **HTTP 401** — the stored access
   token is rejected (stale: Claude Code only refreshes it when Claude Code itself runs; this app
   never writes to the item by design). Implementation verified correct end-to-end; the labeled
   local fallback engaged exactly as specified. Endpoint stays primary. Remaining E1 check: run
   Claude Code once to refresh the sign-in, then confirm the HUD's Claude section shows endpoint
   utilization (2xx) instead of estimates.
10. **Vibe cost line with mixed/unresolved models** (2026-10-29; resolved 2026-11-06): the
    all-or-nothing rule had suppressed the cost line for real mixed-model usage (this machine's
    sessions run `zai-glm-5-3`). Resolved by decision 2026-11-06: `MistralRateCard` renamed
    multi-vendor `VibeRateCard` (Z.ai GLM-5.3 rates added), and partial sums render visibly
    labeled (`total+ · N sessions unpriced`); the budget headline still requires full pricing.
    Rate-card prices are bundled literals needing hand-updates when vendors change them.
11. → **Planned 2026-11-08** (0.2.0 plan, task 1.1/2.4). **Layout-aware shortcut names** (2026-11-08, from the Settings Wave 3 review; should-fix, not
    blocking): `HotKeyShortcut.displayName` maps key codes to US-ANSI letters, so on QWERTZ/AZERTY
    the footer and recorder name the wrong letter (Control–Command–Z shows as …–Y). Fix with
    `UCKeyTranslate` against the current keyboard layout, keeping the US name as fallback.
12. → **Planned 2026-11-10** (0.2.2 plan, 1.2/2.1). **Positional shortcut refusals on non-US layouts** (2026-11-08, 0.2.0 research R1): `systemKeyCodes`
    and the reserved Command-Comma are matched by key position, so on QWERTZ physical Command-Z
    (Undo) is not refused while Command-Y is, and "Command-Comma" text is wrong on AZERTY. The ISO
    `<` key (`kVK_ISO_Section`) is rejected as unsupported. Consider after 0.2.0. (0.2.0 review:
    on Dvorak, Command plus the key labelled C is accepted and would take Copy from every app; docs
    now say "US key position". Fix: derive the blocked codes from `KeyboardLayoutNames` at validation.)
13. → **Planned 2026-11-10** (0.2.2 plan, 1.1). **`try?` in `SectionStateCache`** (2026-11-08, 0.2.0 review; predates the plan, from 834d404):
    lines 28, 29, 42–44 swallow read/decode/write errors, against the project's no-`try?` rule; a
    failed cache write is silent. Log via `Logger` and keep the empty-cache fallback.
14. **Vibe monthly budget counts all stored usage** (2026-11-10, 0.2.2 research R2; deferred by user):
    the headline compares the budget against cost of every session in the store
    (`VibeUsageProvider.swift:179`), not usage since the reset day. Needs a time-window design —
    session snapshots carry no per-day split; journal rows do but rotate away.
15. **Refuse macOS system hotkeys in the recorder** (2026-11-10, 0.2.2 research R1; deferred by user):
    check enabled `CopySymbolicHotKeys` entries (Spotlight, screenshots, Mission Control, user
    customisations) by key code + modifiers, as sindresorhus/KeyboardShortcuts and ShortcutRecorder do.
16. **Claude "Limit resets" inventory** (2026-11-12, 0.3.0 research R2; deferred, confirmed by the user
    2026-11-12 as D10): the claude.ai page's "Limit resets: N available" comes from the
    `cedar_ember` object of `/api/oauth/usage`, which is returned only with `?cedar_ember=1` **and**
    a `User-Agent: claude-cli/<version> (external, cli)` header — otherwise
    `{eligible: false, ineligible_reason: "surface"}`. Reaching it means presenting this app as
    Claude Code, and tools that polled it saw persistent 429s (October 2026). Shape, sources and the
    "N available" arithmetic are in `docs/plans/2026-11-12-v0.3.0/research/findings.md` (R2). Decide
    whether to impersonate the CLI surface at all before scoping a row like Codex's "Reset passes".
17. **Resolved 2026-12-12** by removal of the Claude OAuth service in 4613890. **Claude decoder: pre-0.3.0 `try?` and the `util=` notice log** (2026-11-12, 0.3.0 review in 3.2;
    should-fix, not blocking, predates 0.3.0 — all present in `v0.2.2`): `ClaudeOAuthUsageService.swift`
    `Envelope.init` (`five_hour`/`seven_day`), `Window.init` (`utilization`, `resets_at`) and
    `FlexibleReset` swallow decode errors with `try?` against the project rule, so a malformed window
    becomes a missing headline with no log line. Replace with `do/catch` that logs the key name and
    failure kind only (as `fableWindow` and `LimitRow.value` do since 3.2). Same file: the 2026-10-29 E1
    diagnostic `Usage windows five_hour=present util=NN% …` logs utilization percentages at `.notice`,
    `privacy: .public`, on every fetch — usage numbers, not credentials; decide whether to demote it to
    `.debug` or drop `util=`.
18. ✅ **Done 2026-11-15 — shipped in 0.3.0 (`57ea8cc` on `main`, E1 passed).** **Pace gauge (was on `feature/pace-gauge`, 2026-11-14)** — ADR in `decisions.md`
    (2026-11-14). 2026-11-15: tooltips fixed — `.help` only shows while the app is active (confirmed
    by the user), replaced by `HoverTip.swift` (own click-through tip panel, works inactive; user
    confirmed section and gauge tips in build 3); expanded-view bars that duplicate a gauge removed
    (user choice; build 4, accepted "looks good"). Folded into 0.3.0 (user, 2026-11-15); CHANGELOG,
    README screenshots, CI green (293 tests), fast-forwarded to `main`.
19. **D11 local-run proof** (2026-11-15, from the 0.3.0 plan's last open acceptance check; deferred at
    plan close): show that a full local `xcodebuild test` leaves no new `LLMUsageStatusTests.*` /
    `VibeUsageProviderTests.*` plist in `~/Library/Preferences`. Needs the user's go-ahead for a local
    app-hosted test run; CI already runs the suite.

## Inbox

- **Hover tip waits for a mouse move when the panel opens under the pointer** (2026-11-15, from the
  `HoverTip` design, not observed by the user): AppKit sends no entered event for a tracking area
  created under a resting pointer; `mouseMoved` corrects it on the next move. Unconfirmed whether it matters.
- **"Last updated 14. Nov 2026 at 22:08:15" mixes locales** (2026-11-14, seen in the user's
  screenshots, predates the gauge, not confirmed as worth fixing): the date follows the system
  locale (German) but "at" is English text around it.
- **Superseded 2026-12-12** by removal of the Claude endpoint diagnostic. **Claude usage key diagnostic truncated; new response fields** (2026-11-12, E0, unconfirmed whether worth acting on): the
  `.debug` key-names line is cut by os_log at about 1 KB (ends at `weekly_scoped_shares[allowance_percent<…>`), so later
  keys are invisible — splitting the summary over several lines would fix it. The live response also carries
  `five_hour`/`seven_day` `{limit_dollars, remaining_dollars, used_dollars, locked_reason}`, `weekly_scoped_shares[allowance_percent…]`,
  `seven_day_breakdown`, `spend{…}` and `extra_usage{…}` — candidates for later features. Evidence: plan E0.
- → **Planned 2026-11-12** (0.3.0 plan, 1.2, D9). **0.3.0 — Claude weekly limit as prominent as the 5-hour one** (2026-11-12, user chose "two equal
  headlines"): the Claude headline is the next-resetting window (`ClaudeUsageProvider.swift:82-99`),
  nearly always the 5-hour one; 7-day is only a grey caption while collapsed
  (`UsageStatusView.swift:141`). Design: stack two full headlines (% left, countdown, bar) for 5-hour
  and 7-day; same for Codex when its 5-hour toggle is on. Needs `headlines: [SectionHeadline]` in the
  model; the `SectionStateCache` format changes (old file decodes as empty, logged once — acceptable).
- → **Planned 2026-11-12** (0.3.0 plan, 1.3 diagnostic + Fable decode, 2.1 sub-meter, E0 live key names; limit resets split off to Backlog #16, D10). **0.3.0 — Claude Fable allowance + limit resets** (2026-11-12, from the claude.ai usage page): the
  page shows a third bar "Fable — up to 50% of your weekly limit, resets with the week" and "Limit
  resets: N available" (Full reset; Fable reset · 3, with expiry dates). The OAuth usage decoder
  ignores every top-level key except `five_hour`/`seven_day` (`ClaudeOAuthUsageService.swift:127`),
  so the field names are unknown. First step: a debug-level, key-names-only diagnostic of the
  response's top-level and per-window keys (no values) to find the Fable window and reset fields;
  then a smaller Fable meter nested under the 7-day headline (user agreed 2026-11-12: Fable is a
  slice of the weekly limit, not a peer window) and a resets row like Codex's reset credits.
  Do not guess field names.

- → **Done 2026-11-12** (0.3.0 2.2: `TestDefaults` cleanup helper; the 96 leftovers deleted; local no-new-plist proof awaits a local test run). Test hygiene (2026-11-12): the test suite leaves `LLMUsageStatusTests.UsagePreferences-<UUID>.plist` files in `~/Library/Preferences` (85 found). Tests should call `removePersistentDomain(forName:)` on their suite in tearDown; the leftovers can then be deleted.

- → **Done 2026-11-12** (0.3.0 2.2: zero Swift warnings in integrated and Release builds). 2026-11-10 (0.2.2 Wave 2 build): two Swift compiler warnings: `ShortcutRecorderField.swift:30` (unnecessary `nonisolated(unsafe)` on a `Sendable` `NotificationCenter`) and `ClaudeLogAggregator.swift:144` (deprecated `String(cString:)`). Unconfirmed whether they are new or depend on the Xcode version; the Wave 1 record said no warnings. Candidate for the 3.2 review.
- → **Done 2026-11-10 (0.2.1).** App icon (2026-11-10, E5): the app ships with no icon. A draft (three violet usage bars on a dark
  tile, `02_Design/Exports/icon-draft-1024.png`) is used on the website only, pending approval.
  Adopting an icon in the app needs 0.2.1 (rebuild, notarize, DMG, site swap).
- Post-v1 baseline features (scoping session 2026-11-06, mapped against Directions
  `33_app-minimums.md` HUD/agent tier; user raised these as "what next" candidates):
  - → **Done 2026-11-08** (Settings plan, retired). **Settings window (Command-Comma)** including launch-at-login (`SMAppService`) — the
    most-skipped agent-app minimum — hotkey rebinding (ShortcutKit or recorder view), and a
    version-visible About section (version is currently nowhere in the UI). Recommended first:
    local code only, no infrastructure.
  - → **Planned 2026-11-08** (0.2.0 plan, 1.3/2.2/3.1, E1). **Feedback + Donate** via `AppCitizenshipKit` (right-click menu items): needs the app slug
    in `feedback-submit.php` allow-list and `donate.html` registration on the user's site.
  - → **Planned 2026-11-08** (0.2.0 plan, 1.2/1.4/2.3/3.1). **In-app help** via the vendored HelpMenu approach, adapted to the dockless panel/menu
    (document Control-Option-Command-L, the Claude sign-in refresh behavior, estimates labeling).
  - → **Planned 2026-11-12** (0.3.0 plan, 0.1/1.1/1.4/2.3, E2–E5). **Sparkle auto-update** with EdDSA appcast: gated on the public-distribution go-ahead and
    where the appcast is hosted; last in the sequence by design. Build numbers must stay
    monotonic (`sparkle:version` = build).
- → **Planned 2026-11-10** (0.2.2 plan): Backlog #12 and #13 (above) and the Vibe all-time tokens item (below).
- → **Planned 2026-11-10** (0.2.2 plan, 1.4, D6). Provider on/off in Settings (user request 2026-11-10): Providers section first, three checkboxes; off = hidden + never read; all-off hint; menu items hide.
- **Superseded 2026-12-12** by removal of Claude token reads. Short-session token-lifetime question (2026-11-06): record how long the Claude OAuth access
  token actually lives between Claude Code runs, to set expectations for seeing "Sign-in expired".


- Provider logos/icons in the HUD sections (suggested 2026-10-29 at the Wave 4 handoff): show
  each provider's logo next to its section title to speed up visual scanning of the panel.
  Considerations before scoping: trademark/licensing of vendor marks in a published,
  notarized app; monochrome/template rendering to fit the HUD aesthetic (and dark material);
  sourcing simple official marks vs. custom glyphs; asset size overhead. Related existing
  Inbox item: app icon design in `02_Design/`.
- → **Done 2026-11-10 (0.2.1).** Icon design in `02_Design/` (independent of plan waves; does not gate E1/E2 — default Xcode icon acceptable for 0.1.0).
- → **Planned 2026-11-10** (0.2.2 plan, 1.3/2.2; root cause found: journal rotation + double-counted cached/reasoning tokens, research R2). Vibe "Tokens (all time)" fluctuated across consecutive HUD refreshes (46.9M → 35.2M → 36.8M while
  session count stayed 14, observed 2026-10-29 via user screenshots): the unified store appears to
  rotate/compact sessions, so "all time" may be a mislabel for "all sessions currently in the
  store". Unconfirmed — investigate per-session totals across scans, then consider relabeling.
