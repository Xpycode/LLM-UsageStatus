# PROJECT_STATE — LLM-UsageStatus

**Last updated:** 2026-12-09 (0.4.0 published and verified)

## Identity

**LLM-UsageStatus** — a dockless macOS HUD showing Codex, Claude Code and Mistral Vibe usage.
Swift/SwiftUI, macOS 15+, XcodeGen, non-sandboxed; Developer ID-signed and notarized distribution.

## Now

- **Current public release:** **0.4.0 (400)**, published 2026-12-09. Universal arm64/x86_64 app and DMG built from `479c77c`; notarized, stapled and Gatekeeper accepted.
- **Complete:** accepted Codex collapsed-credit toggle/spending estimates and all-provider 30-day observation history; code review; both headless suites and 295 XCTest tests. Publication commit `394332b` CI run [57](https://github.com/Xpycode/LLM-UsageStatus/actions/runs/48415024791) also passed.
- **Distribution:** [GitHub release](https://github.com/Xpycode/LLM-UsageStatus/releases/tag/v0.4.0), signed Sparkle feed, Homebrew cask and website live. GitHub/Homebrew/website downloads share SHA-256 `532741e3ff507b0b37da7f7f37610c239d49c18647c8e33e0fbe30af4bad0ef4` (4,592,282 bytes). Website source commit `e895ea7`.
- **Update acceptance:** user supplied screenshots of the live 0.3.0 → 0.4.0 offer/download/install/relaunch and Settings 0.4.0 (400). Installed executable matches the release; signature, staple and Gatekeeper verified read-only. No user-desktop control performed.
- **Status:** no active plan or remaining 0.4.0 release gate. Release artifacts remain in ignored `dist/0.4.0/`; evidence is tracked in `docs/verification/2026-12-09-v0.4.0/`.
- **Deferred:** Backlog #14–#17 and #19 and existing Inbox items remain unchanged. No new feature scope selected.

## Recent

- 2026-12-09: 0.4.0 published across all channels; checksums, Homebrew and user-operated Sparkle update verified. Atlas upgrade/preferences smoke passed; task helper apps/test install and local preview server cleaned up.
- 2026-12-09: new features accepted, independently reviewed and committed; CI passed.
- 2026-11-15: 0.3.0 released (Sparkle, Claude headlines and pace gauges).

## Handoff

- Current handoff: [2026-12-09 — 0.4.0 publication complete](sessions/2026-12-09.md#040-publication-complete).
- Publication receipt: [0.4.0 evidence](verification/2026-12-09-v0.4.0/publication.json).
- Decisions: `docs/decisions.md`; backlog: `docs/TASKS.md`.
