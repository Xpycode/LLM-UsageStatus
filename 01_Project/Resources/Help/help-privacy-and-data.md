# Privacy and Data Sources

LLM Usage Status is a display-only utility. It does not change anything in Codex, Claude Code or Mistral Vibe.

## What it reads

- **Codex** — the app reads `$HOME/.codex/auth.json` and sends the required authentication headers only to Codex's usage service.
- **Claude Code** — the HUD checks `$HOME/Library/Application Support/LLM-UsageStatus/claude-status.json` and then `$HOME/Library/Application Support/Nudge/claude-status.json`. It uses only rate limits from these files and falls back to local estimates from `$HOME/.claude/projects`. It never requests Claude credentials or contacts Claude's usage service.
- **Mistral Vibe** — Vibe's local session store (`$HOME/.vibe/logs/session/unified`): the session journals and the per-session usage counters. No network request is made for Vibe.

Turning a provider off stops the HUD reading its data. Turning Claude Code off also cancels the current refresh and clears the saved display. Usage history stays on this Mac. Independent scripts can keep saving files. See Claude Code to remove optional capture.

## Credentials

Codex sign-in tokens are read in memory when needed. They are never stored, logged or shown by this app. The app never refreshes or modifies them.

## What is stored

Your display preferences are saved: which providers are on, the Codex 5-hour and collapsed-credit toggles, the Vibe budget and reset day, your chosen shortcut and window positions. The app also keeps the last-seen usage values for each provider in `$HOME/Library/Application Support/LLM-UsageStatus/last-sections.json`, so that after a relaunch the panel can show them, with their timestamps, until the next refresh. Codex also stores up to 30 days of balance observations (capped at 10,000 readings), timestamps and a hashed account scope in `codex-credit-history.json` in the same folder. Observations are pruned on refresh and replaced when the account changes. No credentials or raw account IDs are stored.

## Usage history

History records what each refresh found. When the panel shows **Previous limits**, history records any local estimates or missing limits without counting the old gauges as a new reading. Failures are separate events. The observation time and the underlying data timestamp are stored separately. Opening the panel triggers a refresh. The HUD does not poll in the background.

Files `codex.json`, `claude.json` and `vibe.json` in the app's `history` subfolder hold up to 30 days of observations, pruned when that provider refreshes, capped at 10,000 events each. Reset, top-up, source and known account-change boundaries are marked. Codex account IDs are hashed; Claude account identity is unknown to the current usage reader. Local-log totals belong to this Mac's logs. No credentials, raw account IDs or raw API responses are saved. This history prepares data for future trends; there is no history chart yet.

## What is sent over the network

- Usage requests to the Codex usage service.
- **Update checks** — once a day while **Check for updates automatically** is on, and whenever you choose **Check for Updates…**, the app downloads this project's release list (appcast.xml) from GitHub. The request names the app and its version; no system information or usage data is sent.
- **Update downloads** — only after you choose **Install Update**, the app downloads the new version's disk image from GitHub Releases.
- **Send Feedback…** sends your message to the developer's server only when you submit the form. No logs or usage data are attached.
- **Leave a Tip** just opens a web page in your browser.

There is no telemetry.
