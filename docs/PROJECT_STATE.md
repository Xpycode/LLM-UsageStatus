# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-09 (code reviewed; history checks added to CI; full tests pending)

## Identity

**LLM-UsageStatus** — a dockless macOS HUD that shows usage status for multiple LLM CLIs
(Codex/ChatGPT, Claude/Claude Code, Mistral/Vibe) in one panel. Successor concept to
CodexUsageStatus (which covers Codex only and stays as is). Intended for publication:
Developer ID signed, notarized, zero configuration for end users.

- **Stack:** Swift / SwiftUI, macOS 15+, XcodeGen, non-sandboxed (reads CLI-owned files in the user home).
- **Model:** reuse of the proven CodexUsageStatus architecture (NSPanel HUD, global hotkey,
  in-memory token reading), extended with a multi-provider service layer.

## Now

- **Focus:** reviewed the accepted Codex credit display/counters and all-provider 30-day history, including new/untracked files; no confirmed functional or security defects found. Changes are uncommitted and unreleased; no active plan.
- **Next:** commit/push with user authorization to run the full suite in CI, then `/check ship` before release preparation. Both history checks are now wired into CI and pass locally from its working directory. Remote CI has not run on this revision. 0.4.0 is the proposed next version, not yet assigned.
- **Acceptance:** user accepted both feature builds on 2026-12-09. Debug build, test-bundle compilation, targeted headless checks and Atlas checks passed; full tests on this revision remain pending.
- **Release gates:** clean committed source, version/build bump, full test pass, signed/notarized universal Release artifact and smoke test, then GitHub/Sparkle/Homebrew/website updates. No publication authorized yet.
- **Current public release:** 0.3.0 (300); release/website verified 2026-11-15, not rechecked today. Older CI evidence (295 tests) applies to that release only.
- **Accepted candidate:** preserved locally in ignored `04_Exports/2026-12-09-history-review/`, with bundle identity and build logs; exact path/checksum in the current handoff. Current user-desktop process state is not verified.
- **Deferred:** Backlog #14–#17 and #19; five open Inbox items. Keep optional work out of this release review unless a concrete blocker emerges.

## Recent

- 2026-12-09: user accepted all new features; release-readiness check identified remaining review/test/distribution gates. Preserved the candidate and logged next session's final code review.
- 2026-12-09: added 30-day refresh history for all providers, numeric/source metadata, separate failures and comparison boundaries; headless and Atlas checks passed.
- 2026-12-09: added the saved collapsed-credit toggle, spending estimates and hourly/daily budget; builds, headless checks and Atlas toggle/relaunch/layout checks passed.
- 2026-11-15: 0.3.0 released through GitHub, Homebrew and Sparkle; installed and website updated.
- 2026-11-15: pace gauge and inactive-panel hover tips accepted; refresh no longer resizes the panel.

## Handoff

- Current handoff: [2026-12-09 — Review and CI follow-up](sessions/2026-12-09.md#review-and-ci-follow-up) — reviewed features, uncommitted; full tests and release gates pending. Earlier Resume blocks are historical.
- Decisions: `docs/decisions.md`
