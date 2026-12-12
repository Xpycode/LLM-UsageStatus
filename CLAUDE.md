# LLM-UsageStatus

## Quick Start

```bash
# Project does not exist yet; commands below are the target shape once 01_Project/ is scaffolded.
cd 01_Project
xcodegen generate
xcodebuild -scheme LLM-UsageStatus -configuration Debug -destination 'platform=macOS' build
```

## Tech Stack

- Swift / SwiftUI — macOS 15 or newer baseline
- Architecture: provider protocol + per-provider services, HUD panel via NSPanel (following CodexUsageStatus)
- Persistence: display preferences (UserDefaults) plus the last-seen display values per provider
  (`~/Library/Application Support/LLM-UsageStatus/last-sections.json`, via `SectionStateCache`) so
  a relaunch shows them with timestamps; provider history is kept locally for up to 30 days without credentials

## Project Structure

```
01_Project/         # Xcode sources once implementation starts
02_Design/          # Icon design sources and exports
03_Screenshots/     # Promotional screenshots
04_Exports/         # Built apps (gitignored)
docs/               # Directions documentation
specs/              # Feature specifications
```

## Rules

### Threading
- ViewModels: Always `@MainActor`
- Services: Always `actor`
- Never access shared state from multiple threads without synchronization

### Error Handling
- Never use `try?` to swallow errors
- A failed provider refresh retains prior values with an update-failed message (CodexUsageStatus pattern)

### State Management
- Use `@Observable` for view models
- Reassign parent when mutating nested structs

### Security
- Codex reads `$HOME/.codex/auth.json` in memory. Send authentication headers only to the
  Codex usage service. Never log or persist credentials.
- Claude reads `claude-status.json` under `$HOME/Library/Application Support/LLM-UsageStatus`
  (optional capture), then `$HOME/Library/Application Support/Nudge`. Use the first snapshot
  with active limits, never merge files, and hide expired windows. Fall back to labeled
  estimates from `$HOME/.claude/projects`. No Claude Keychain or network access, automatic
  CLI invocation or settings edits. Disabled providers skip reads. Capture runs independently.
- Vibe reads the local session store under `$HOME/.vibe/logs/session/unified`.
- Estimates are always labeled as estimates

## Critical Rules (Learned the Hard Way)

- Claude snapshot save time is local. Never infer server freshness or remaining allowance from logs.

## Known Issues

- None yet.

## Current Focus

- Spec created; resolve open questions, then `/make-plan`. See `docs/PROJECT_STATE.md`.
