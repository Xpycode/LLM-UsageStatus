# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-12 (Claude acceptance)

**Phase:** Implementation <!-- Phase changed: 2026-12-12 -->

## Identity

**LLM-UsageStatus** — a dockless macOS HUD showing Codex, Claude Code and Mistral Vibe usage.
Swift/SwiftUI, macOS 15+, XcodeGen, non-sandboxed; Developer ID-signed and notarized distribution.

## Now

- **Current public release:** **0.4.0 (400)**, published 2026-12-09. Universal arm64/x86_64 app and DMG built from `479c77c`; notarized, stapled and Gatekeeper accepted.
- **Distribution:** [GitHub release](https://github.com/Xpycode/LLM-UsageStatus/releases/tag/v0.4.0), signed Sparkle feed, Homebrew cask and website live. GitHub/Homebrew/website downloads share SHA-256 `532741e3ff507b0b37da7f7f37610c239d49c18647c8e33e0fbe30af4bad0ef4` (4,592,282 bytes). Website source commit `e895ea7`.
- **Update acceptance:** user supplied screenshots of the live 0.3.0 → 0.4.0 offer/download/install/relaunch and Settings 0.4.0 (400). Installed executable matches the release; signature, staple and Gatekeeper verified read-only. No user-desktop control performed.
- **Status:** 0.4.0 release complete. Release artifacts remain in ignored `dist/0.4.0/`. Evidence is tracked in `docs/verification/2026-12-09-v0.4.0/`.
- **Execution:** [Claude usage without Keychain prompts](plans/2026-12-12-claude-statusline/IMPLEMENTATION_PLAN.md) — Wave 3 tasks 3.1 and 3.2 complete (7/7). E2 and synthetic E3 passed. Awaiting live Claude confirmation.
- **Next:** Confirm matching allowances and an intact terminal status line after one live Claude reply. The installed release still uses Claude OAuth.
- **Deferred:** 5 open Backlog items (#14–#17, #19) and 5 unplanned Inbox observations/ideas; historical mapped/completed entries remain for reference.

## Recent

- 2026-12-12: All 267 hosted tests passed. Atlas verified upgrade, stale warnings and recovery.
- 2026-12-12: Packaged Claude capture passed offline. Fixed extreme transcript counts and missing estimate text in hover summaries.
- 2026-12-12: The development build reads Claude snapshots without Keychain access. Atlas verified both views with synthetic Nudge data.
- 2026-12-12: Claude snapshot reader, capture script and history compatibility passed offline checks. The app and test bundle compiled.
- 2026-12-09: 0.4.0 published across all channels; checksums, Homebrew and user-operated Sparkle update verified. Atlas upgrade/preferences smoke passed; task helper apps/test install and local preview server cleaned up.

## Handoff

- Current handoff: [2026-12-12 — Claude acceptance](sessions/2026-12-12.md#resume-acceptance).
- Publication receipt: [0.4.0 evidence](verification/2026-12-09-v0.4.0/publication.json).
- Decisions: `docs/decisions.md`; backlog: `docs/TASKS.md`.
