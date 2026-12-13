# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-13 (0.5.0 published)

**Phase:** Maintenance <!-- Phase changed: 2026-12-13 -->

## Identity

**LLM-UsageStatus** — a dockless macOS HUD showing Codex, Claude Code and Mistral Vibe usage.
Swift/SwiftUI, macOS 15+, XcodeGen, non-sandboxed; Developer ID-signed and notarized distribution.

## Now

- **Current public release:** [0.5.0 (500)](https://github.com/Xpycode/LLM-UsageStatus/releases/tag/v0.5.0), published 13 December 2026. Claude now reads local snapshots without Keychain access.
- **Distribution:** Signed and notarized universal app and DMG. GitHub, Sparkle, Homebrew and the website verified. The release receipt records checksums and source versions.
- **Next:** Confirm the live 0.4.0 to 0.5.0 in-app update when convenient. Publication is complete. No active implementation plan.
- **Deferred:** 4 open Backlog items (#14–#16, #19) and 3 unplanned Inbox observations/ideas; historical mapped/completed entries remain for reference.

## Recent

- 2026-12-13: Released 0.5.0 after 267 hosted tests passed. Atlas checked the notarized app and the live Claude setup guidance.
- 2026-12-12: User accepted [Claude usage without Keychain prompts](plans/2026-12-12-claude-statusline/IMPLEMENTATION_PLAN.md). Merged into main with all seven tasks and three acceptance gates complete.
- 2026-12-12: All 267 hosted tests passed. Atlas verified upgrade, stale warnings and recovery.
- 2026-12-12: Packaged Claude capture passed offline. Fixed extreme transcript counts and missing estimate text in hover summaries.
- 2026-12-12: The development build reads Claude snapshots without Keychain access. Atlas verified both views with synthetic Nudge data.

## Handoff

- Current handoff: [2026-12-13 — 0.5.0 published](sessions/2026-12-13.md#resume).
- Publication receipt: [0.5.0 evidence](verification/2026-12-13-v0.5.0/publication.json).
- Decisions: `docs/decisions.md`; backlog: `docs/TASKS.md`.
