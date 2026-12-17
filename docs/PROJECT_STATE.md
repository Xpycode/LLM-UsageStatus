# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-17 (Claude session fix and validation)

**Phase:** Maintenance <!-- Phase changed: 2026-12-13 -->

## Identity

**LLM-UsageStatus** — a dockless macOS HUD showing Codex, Claude Code and Mistral Vibe usage.
Swift/SwiftUI, macOS 15+, XcodeGen, non-sandboxed; Developer ID-signed and notarized distribution.

## Now

- **Current public release:** [0.5.0 (500)](https://github.com/Xpycode/LLM-UsageStatus/releases/tag/v0.5.0), published 13 December 2026. Claude now reads local snapshots without Keychain access.
- **Distribution:** Signed and notarized universal app and DMG. GitHub, Sparkle, Homebrew and the website verified. The release receipt records checksums and source versions.
- **Unreleased:** On `fix/claude-session-limits`, Claude retains labeled, unexpired readings through empty snapshots and cancels reads when disabled. No active implementation plan.
- **Next:** 0.5.1 (501) is packaged and ready for a publication decision. Apple accepted the app and DMG built from 3565a45. Both tickets were stapled, Gatekeeper accepted both artifacts, and the ZIP and DMG checksums passed. The notarized app launched in Atlas. The public release remains 0.5.0.
- **Deferred:** 4 open Backlog items (#14–#16, #19) and 3 unplanned Inbox observations/ideas; historical mapped/completed entries remain for reference.

## Recent

- 2026-12-17: Fixed a post-disable Claude snapshot read found in release review. All 269 isolated tests and six offline checks passed. The universal Release build passed. A pending action in another Atlas session blocked the hosted run and revised Help check.
- 2026-12-17: Reproduced an idle Claude session overwriting both limits every 15 seconds. Atlas verified retention across relaunch and replacement by a weekly-only reading. The user accepted the live collapsed and expanded gauges.
- 2026-12-13: Released 0.5.0 after 267 hosted tests passed. Atlas checked the notarized app and the live Claude setup guidance.
- 2026-12-12: User accepted [Claude usage without Keychain prompts](plans/2026-12-12-claude-statusline/IMPLEMENTATION_PLAN.md). Merged into main with all seven tasks and three acceptance gates complete.
- 2026-12-12: All 267 hosted tests passed. Atlas verified upgrade, stale warnings and recovery.

## Handoff

- Current handoff: [2026-12-17 — Claude limits and remaining checks](sessions/2026-12-17.md#resume).
- Publication receipt: [0.5.0 evidence](verification/2026-12-13-v0.5.0/publication.json).
- Decisions: `docs/decisions.md`; backlog: `docs/TASKS.md`.
