# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-17 (0.5.1 installed update accepted)

**Phase:** Maintenance <!-- Phase changed: 2026-12-13 -->

## Identity

**LLM-UsageStatus** — a dockless macOS HUD showing Codex, Claude Code and Mistral Vibe usage.
Swift/SwiftUI, macOS 15+, XcodeGen, non-sandboxed; Developer ID-signed and notarized distribution.

## Now

- **Current public release:** [0.5.1 (501)](https://github.com/Xpycode/LLM-UsageStatus/releases/tag/v0.5.1), published 17 December 2026. Claude retains unexpired limits through empty updates and cancels pending reads when disabled.
- **Distribution:** Verified the notarized DMG through GitHub, Sparkle, Homebrew and the website. No active implementation plan.
- **Acceptance:** The user confirmed the installed update to 0.5.1 worked on their main account. Publication CI could not acquire a hosted macOS runner.
- **Deferred:** 4 open Backlog items (#14–#16, #19) and 3 unplanned Inbox observations/ideas; historical mapped/completed entries remain for reference.

## Recent

- 2026-12-17: Published 0.5.1 after 269 hosted tests and the revised Help check passed. The user confirmed the installed update. Release archive checksums passed again after build-cache cleanup.
- 2026-12-17: Fixed a post-disable Claude snapshot read found in release review. All 269 isolated tests and six offline checks passed. The universal Release build passed. A pending action in another Atlas session blocked the hosted run and revised Help check.
- 2026-12-17: Reproduced an idle Claude session overwriting both limits every 15 seconds. Atlas verified retention across relaunch and replacement by a weekly-only reading. The user accepted the live collapsed and expanded gauges.
- 2026-12-13: Released 0.5.0 after 267 hosted tests passed. Atlas checked the notarized app and the live Claude setup guidance.
- 2026-12-12: User accepted [Claude usage without Keychain prompts](plans/2026-12-12-claude-statusline/IMPLEMENTATION_PLAN.md). Merged into main with all seven tasks and three acceptance gates complete.

## Handoff

- Current handoff: [2026-12-17 — 0.5.1 acceptance and maintenance handoff](sessions/2026-12-17.md#resume).
- Publication receipt: [0.5.1 evidence](verification/2026-12-17-v0.5.1/publication.json).
- Decisions: `docs/decisions.md`; backlog: `docs/TASKS.md`.
