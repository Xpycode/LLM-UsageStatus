# Multi-Provider Usage HUD Specification

**Status:** Approved
**Created:** 2026-10-29
**Last Updated:** 2026-12-12 (Claude status line snapshots, unreleased)

---

## Problem Statement

### What problem does this solve?

One glance at the remaining/used usage of all the LLM CLIs the user runs — Codex/ChatGPT,
Claude/Claude Code, Mistral/Vibe — in a single dockless HUD, instead of separate tools or
guesswork. Intended for publication: provide useful local totals without extra CLI setup.

### Who has this problem?

Developers using multiple LLM CLIs on macOS; the author first, then the general CLI-user public
after release.

### How do they solve it today?

CodexUsageStatus covers Codex only. Claude Code and Vibe usage are checked by visiting web
consoles or remembering the last `/usage`-style output; nothing shows all three at once.
Recurring daily friction (multiple times per working session).

- Choice and why now: build a new app (not extending CodexUsageStatus) with a clean multi-provider
  architecture — see `docs/decisions.md` 2026-10-29. Proven HUD/hotkey/Codex patterns are reused as
  reference implementations.
- Investment and trade-off: "solid" — a working app with tests, fixtures and a clean provider
  protocol, like CodexUsageStatus; not a full product with settings UI and auto-updater in v1.
- Reconsider when: the Codex usage endpoint breaks irreversibly, the local log formats of Claude
  Code or Vibe change incompatibly with unreasonable maintenance cost, or scope expands beyond
  display-only usage status.

---

## Proposed Solution

### One-Liner

A dockless macOS HUD, toggled by a global hotkey, that shows one usage section per provider —
Codex, Claude Code, Mistral Vibe — each fed by its own service, with optional Claude capture.

### Key Capabilities

1. **Codex section** — authoritative allowance: weekly allowance remaining with renewal countdown,
   credits, available reset passes, optional five-hour limit (port of CodexUsageStatus behavior).
2. **Claude Code section** — show the available 5-hour and 7-day allowances from a local
   status line snapshot. Check `$HOME/Library/Application Support/LLM-UsageStatus/claude-status.json`
   (optional user-configured capture), then `$HOME/Library/Application Support/Nudge/claude-status.json`
   (automatic). Use the first file with any active window. Never merge across files or sessions.
   Fall back to labeled estimates from `$HOME/.claude/projects/**/*.jsonl`.
3. **Mistral Vibe section** — locally aggregated usage: tokens per rolling period (and optionally
   derived cost) from `$HOME/.vibe/logs/session/unified/*/journal/*.jsonl`. Optionally, the user can
   set a monthly budget (amount + reset day; Mistral publishes no allowance API): with a budget,
   the section leads with an estimated percent-left headline and a dollars-per-day quote derived
   from the local cost estimate; without one, it stays token-first with no percentage but shows a
   compact glance line of the last 24 hours (estimated spend where every contributing session's
   model price resolves, plus the token count), visibly labeled as an estimate.
4. **Provider isolation** — a missing CLI shows "not detected"; a failing refresh shows the last
   good values with a failure message; providers never break each other.
5. **HUD interaction** — same interaction model as CodexUsageStatus: global hotkey toggle,
   click-elsewhere dismissal, draggable panel, refresh on open.
6. **Headline-first sections** (accepted 2026-10-29 at E1 review) — every populated section leads
   with one glance line: **percentage left until the next reset** for its primary window, the reset
   countdown, and — where a remaining quantity exists (Codex credits, Vibe budget) — an estimated
   per-day amount for the remaining days, visibly labeled as an estimate. Utilization meters render
   as "X% left". The full detail (meters, token counts, credits, passes, sessions, cost) is
   available on demand: click a section to expand it inline, click again to collapse; hovering
   shows a compact tooltip summary.

### User Flow

1. Source/input: CLI-owned local files (`$HOME/.codex/auth.json`, `$HOME/.claude/projects/**/*.jsonl`,
   `$HOME/.vibe/logs/session/unified/*/journal/*.jsonl`), local Claude snapshots and the Codex usage endpoint.
2. User action: presses the global hotkey.
3. Destination/output: the HUD panel shows one section per provider with refreshed values.
4. Observable outcome: each installed CLI's numbers appear within seconds; absent CLIs show
   "not detected"; missing Claude limits are never guessed.

### Usefulness or Feasibility Check

- Nudge's file layout can change. Claude Code can omit either limit. The optional helper
  gives users without Nudge a way to save available limits.
- Smallest check: fixture-based readers for both log formats produce correct aggregates — part of
  the plan's acceptance, not a separate experiment.

---

## Acceptance Criteria

### Core Functionality

- [ ] Given all three CLIs have usable data, when the user toggles the HUD, then all three
      sections show available values and their timestamps.
- [ ] Given Codex signed in, when the Codex section refreshes, then it shows weekly allowance
      remaining with renewal countdown, credits, and available reset passes, matching
      CodexUsageStatus semantics (unavailable fields labeled as such, never guessed).
- [ ] Given Claude Code reports 20% and 65% used, when the panel opens, show 80% and 35%
      left with independent countdowns and a snapshot label. A local save time cannot establish
      server freshness. A rewrite alone triggers neither refresh nor history.
- [ ] Given a missing, invalid or expired window, omit it everywhere including hover and
      accessibility. At reset, hide it even during refresh. Preserve any other active window.
- [ ] Given no usable snapshot, show estimated seven-day transcript totals when available,
      a waiting hint for detected Claude without activity or the absent state without evidence.
      Distinguish read failures from absence. Retain only active stale windows on failure.
- [ ] Given an upgrade, preserve history but never seed the HUD from old Claude endpoint
      gauges, Fable data or obsolete sign-in advice. Record new snapshots with unknown identity.
- [ ] Given Claude disabled, skip provider reads. Independent status line scripts remain
      under user control. The HUD never installs them or changes settings.
- [ ] Given Vibe sessions exist, when the Vibe section refreshes, then it shows rolling-period
      token aggregates from the session journals.
- [ ] Given a provider's CLI is not installed, when the HUD opens, then that section shows
      "not detected" and the other sections still populate.
- [ ] Given the user presses the hotkey, when the panel is hidden, then it shows; when visible,
      then it hides (with the CodexUsageStatus hotkey-registration failure fallback: warning-icon
      menu with Show HUD / Retry Shortcut / Quit).
- [ ] Given no HUD setup, read available local inputs and use existing Codex authentication.
      Without Nudge, Claude gauges require optional capture. Local estimates need no setup.
- [ ] Given a populated section, show percentage left and reset countdowns for its available
      windows (Codex weekly, Claude five-hour and/or seven-day, Vibe monthly when configured).
- [ ] Given a section with a quantifiable remaining amount, when the headline renders, then it
      shows the estimated per-day amount for the remaining days, visibly labeled as an estimate.
- [ ] Given a populated section, when the user clicks it, then it expands to show the full detail;
      clicking again collapses it; hovering shows a compact tooltip summary of the detail.
- [ ] Given the user configured a Vibe monthly budget, when the Vibe section refreshes, then the
      headline shows an estimated percent left and dollars-per-day quote until the configured
      reset; given no budget is configured, then the Vibe section shows no percentage.
- [ ] Given no budget is configured but the Vibe store has recent activity, when the HUD renders,
      then the collapsed Vibe section shows a compact last-24-hours glance line (estimated spend
      when fully price-resolvable, plus token count), visibly labeled as an estimate; given no
      activity in the window, then no glance line is shown.
- [ ] Given any quantity is rendered, when it is formatted, then thousands grouping is correct and
      consistent for the user's locale (no mangled separators).

### Edge Cases

- [ ] Given a provider refresh fails, when the panel is open, then prior unexpired values remain with an
      update-failed message and the last successful update time.
- [ ] Given malformed or partially unreadable log lines, when aggregation runs, then valid lines
      are counted and the section notes incomplete data rather than failing entirely.
- [ ] Given empty or fresh CLIs with no sessions yet, when the HUD opens, then sections show
      zero/none states without errors.
- [ ] Given very large transcript or journal files, when the HUD opens, then aggregation completes
      without blocking the UI unacceptably (bounded reading, off-main-thread).

### Error States

- [ ] Given the Codex endpoint is unreachable, when the Codex section refreshes, then it shows the
      failure and retains prior values; other sections are unaffected.
- [ ] Given the Codex auth file is missing, when the HUD opens, then the Codex section shows
      "not detected".

---

## Technical Considerations

### Dependencies

- SwiftUI, AppKit (NSPanel), Carbon/RegisterEventHotKey — as proven in CodexUsageStatus.
- XcodeGen for project generation; no third-party runtime dependencies intended.

### Architecture Notes

- `Provider` protocol (Swift, actor-based services) with three implementations; a
  `UsageSnapshot`-style shared display model per section; HUD view renders sections independently.
- File readers must be resilient: line-by-line JSON parsing, skip-and-count malformed lines.
- Codex service: port from CodexUsageStatus including its decoder and no-credential-logging rules.
- App is non-sandboxed to read user-home CLI files; distribution via Developer ID + notarization
  (same as CodexUsageStatus; see Directions `61_distribution-notarization.md` at release time).

### Performance

- Aggregation reads potentially thousands of JSONL lines; run off the main actor, refresh on panel
  open (not continuous polling), like CodexUsageStatus.

### Security

- The Codex bearer token/account header is read in memory and sent only to the Codex usage
  service; never logged, never persisted (CodexUsageStatus rule, unchanged).
- No Claude Keychain access, network requests or automatic CLI invocation by the HUD.
  Read bounded local snapshots off the main actor. Only use numeric percentages and future
  Unix reset seconds from the two windows. The optional helper writes only these fields,
  privately and atomically. Never log or retain raw payloads or transcript contents.

---

## Out of Scope

- Settings UI, editable hotkey, launch-at-login, About/Help window, auto-updater (CodexUsageStatus
  parity: none of these in v1).
- Cost/billing display for Codex or Claude beyond vendor-reported numbers; Vibe cost display is an
  open question, not a v1 promise.
- Buying credits, redeeming passes, or any state mutation in the CLIs.
- Windows/Linux, menu-bar (non-HUD) presentation, iOS.
- Reading Claude Code or Vibe conversation contents for anything but token counts.

---

## Open Questions

| Question | Status | Answer |
|----------|--------|--------|
| Which Claude plan limits to encode as estimate baselines (Pro vs Max tiers), and are they configurable per install? | Resolved | None encoded. Use status line percentages or labeled local totals. See decisions 2026-12-12. |
| Should the Vibe section show derived cost from model prices, or tokens only? | Resolved | Tokens-only primary; a derived cost line appears only when a price triple resolves for the model (bundled updatable rate card; config prices take precedence), hidden otherwise. |
| Which global hotkey (CodexUsageStatus uses Control-Option-Command-X)? | Resolved | Control-Option-Command-L. |
| Claude weekly window semantics: rolling 7 days vs calendar week (community tools disagree)? | Resolved | Display the status line's `resets_at`; local fallback shows a rolling 7-day aggregate labeled as an estimate; no hardcoded cadence. |
| Display "sessions" from Vibe's older non-unified session logs too, or only the unified store? | Resolved | Unified store only in v1; legacy layouts out of scope. |

---

## Related

- Decisions: `docs/decisions.md` (2026-12-12 and 2026-10-29 entries)
- Reference implementation: `/Users/sim/ProgrammingProjects/1-macOS/CodexUsageStatus`
- Sessions: `docs/sessions/2026-10-29.md`
