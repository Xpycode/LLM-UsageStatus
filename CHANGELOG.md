# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.5.1] - 2026-12-17

### Fixed

- When an idle Claude Code session saves an empty snapshot, the HUD keeps
  unexpired gauges and shows their original save time. It labels the account
  as unverified. A new reading replaces the previous gauges.
- Turning Claude Code off cancels an in-progress refresh and clears the saved
  display. Usage history stays on this Mac.

## [0.5.0] - 2026-12-13

### Changed

- Claude Code gauges now use local status line snapshots. The HUD no longer
  requests Claude Keychain access or refreshes directly from Claude's service.
  Nudge snapshots work automatically. If you relied on the service alone,
  [set up optional capture](01_Project/Resources/Help/help-claude-code.md)
  to restore gauges. Without active limits, local estimates remain available.
- Other devices' activity may be missing until Claude Code replies on this Mac.
  The save time describes the local file. Each gauge expires at its own reset.
  The status line provides no Fable gauge. Existing history is preserved.

## [0.4.0] - 2026-12-09

### Added

- Local 30-day observation history for all three providers, recorded on refresh with
  full display snapshots, numeric quantities, source/estimate metadata and separate
  failure events. Records mark reset/top-up/source/account boundaries and are capped
  at 10,000 per provider; no background polling or history chart is introduced.

- Saved Settings toggle to show Codex credits in the collapsed card.
- Expanded Codex spending estimates for the last hour and 24 hours, with observed coverage,
  plus a projected hourly/daily budget until the weekly reset. Spending history stays local,
  is bounded to 30 days on refresh, and is isolated by hashed account scope.

## [0.3.0] - 2026-11-15

### Added

- **Automatic updates.** The app checks this project's release feed once a
  day and offers a new version in an alert with its release notes; the update
  installs only after you choose Install Update. Updates are notarized disk
  images from GitHub Releases, verified with the app's own signing key before
  they replace the app.
- **Check for Updates…** in the right-click menu, after Settings…, and in the
  warning menu-bar item that appears when the shortcut cannot be registered.
- Settings has a new **Updates** section: Check for updates automatically (on
  by default), a Check for Updates… button and the time of the last check.
- **Pace gauges.** Each limit headline is now a round gauge instead of a bar:
  the outer ring is the usage left, the inner pie is the time left in that
  window. The ring turns orange when you have less usage left than time left,
  so you can see at a glance whether you are ahead of or behind pace.
- **Hover for details.** Point at a gauge to see its countdown with the share
  of time left, the reset date and time and whether you are on pace; where a
  budget is known, it also estimates how much you can use per day. The tips
  also appear while another app is in front. Countdowns now add
  "(N% time left)" when the window length is known.
- Claude Code shows the 5-hour and the 7-day limit as **two headlines**, each
  with its own gauge and percent left. The 7-day limit is no longer a grey line
  under the 5-hour headline.
- A smaller **Fable** gauge beside Claude's 7-day gauge shows the percent left
  of your Fable allowance, when Claude reports one (Max and similar plans). It
  resets with the weekly limit.
- With **Show 5-hour limit** on, Codex shows the 5-hour limit as a second
  headline under its weekly limit.
- A **Settings** gear in the panel header, next to the show/hide shortcut.

### Changed

- The panel header shows just the show/hide shortcut under the underlined
  app name; clicking elsewhere still dismisses the panel.
- An expanded section no longer repeats a limit as a bar when its gauge
  already shows it.

### Fixed

- Expanding or collapsing a section no longer makes the panel or its text
  jump for a moment.
- The panel no longer grows and shrinks by a line on every refresh: Updating…
  now takes the place of the Last updated line.
- The Codex **Show 5-hour limit** toggle no longer hides Claude's 5-hour
  meter and countdown.
- The last-seen values saved by 0.2.2 still load after updating, so the panel
  shows them at once after the first relaunch.

## [0.2.2] - 2026-11-11

### Added

- Settings has a new **Providers** section, first in the window: one checkbox
  each for Codex, Claude Code and Mistral Vibe, all on by default. A provider
  that is off is hidden from the panel and never read or fetched, and its
  right-click items (Show 5-hour limit, Set Vibe Monthly Budget…) are hidden.
  With all three off the panel shows a short hint.
- The ISO key next to Left Shift (`<` on many European keyboards) can be
  used in the show/hide shortcut.

### Changed

- **Vibe numbers are lower than in 0.2.1, and now correct.** Earlier versions
  added cached tokens on top of input and reasoning tokens on top of output,
  although Vibe already counts them inside those numbers. Tokens were counted
  up to twice, and cached tokens were charged twice — once at the full input
  price — so the cost estimate and the budget headline were several times too
  high. Cached tokens are now
  charged once, at the cached price.
- Vibe "Sessions" counts the sessions you started. Sub-agent sessions are
  folded into their parent; their tokens and cost still count in the totals.

### Fixed

- Vibe "Tokens (all time)" and the cost come from Vibe's own per-session
  counters, so they match Vibe exactly and no longer drop when Vibe deletes
  old log files.
- Refused shortcuts follow the keyboard layout. On German QWERTZ, Command plus
  the key labelled Z is refused and the key labelled Y is accepted; on Dvorak
  the key that types C is refused. A saved shortcut keeps working after a
  layout switch.
- Command-Comma opens Settings from the key that types a comma on the current
  layout (for example AZERTY) and follows layout switches while the panel is
  showing.
- Failures to read or write the last-seen values cache are now logged instead
  of silently ignored.

## [0.2.1] - 2026-11-10

### Added

- App icon: three violet usage bars on a dark tile, drawn on the standard
  macOS icon grid. Shows in Finder, Launchpad and Login Items. No functional
  changes.

## [0.2.0] - 2026-11-10

### Added

- Settings window (right-click menu → Settings…, or Command-Comma while the
  panel is showing) with three sections: Startup (launch at login, read from
  macOS's real login-item state), Shortcut (record a new show/hide chord;
  applies immediately and survives restarts) and About (version and build).
- In-app Help: right-click → LLM Usage Status Help opens a searchable Help
  window with topics on the panel, each provider, estimates, the shortcut,
  privacy and troubleshooting. Command-? reopens it while Help or Settings is
  in front. Also available from the shortcut-failure menu.
- Send Feedback… opens a feedback form (message, optional email, app and
  macOS version; no logs, usage data or credentials are attached).
- Leave a Tip opens the app's donate page in the default browser.
- The Claude section's local fallback shows a glance line with the reason
  (for example "Sign-in expired") and a hint to run Claude Code to refresh
  the sign-in.
- Each provider's last populated section is remembered across launches, so a
  relaunch while offline or throttled shows last-known values with honest
  timestamps (stored in `~/Library/Application Support/LLM-UsageStatus/`;
  no credentials).
- Third-party notices for MarkdownUI, NetworkImage and cmark ship in the app.

### Changed

- Shortcut names follow the keyboard layout: on QWERTZ, AZERTY and other
  Latin layouts the footer, recorder and shortcut-failure menu name the key
  printed on the keycap (non-Latin input sources use the last ASCII-capable
  layout). The binding itself is unchanged.
- Vibe cost estimates cover Z.ai GLM models as well as Mistral models; when
  some sessions use an unpriced model the partial total is labeled
  (`total+ · N sessions unpriced`). The budget headline still requires a
  fully priced total.
- Dollar amounts always render as `$10.97`, independent of the system locale.

### Fixed

- Standard Command shortcuts (for example Command-C) are refused as the
  show/hide shortcut (matched by US key position); an unreadable stored shortcut falls back to the default.

## [0.1.0] - 2026-10-29

### Added

- Headline-first sections: every populated section leads with the percent left
  until its next reset and a live countdown, plus an estimated per-day amount
  for the remaining days where a remaining quantity exists.
- On-demand detail: click a section to expand or collapse its full detail;
  hover for a compact tooltip summary. Meters read "X% left".
- Optional Mistral Vibe monthly budget (amount + reset day, right-click menu):
  with a budget set, the Vibe headline shows an estimated percent left and
  dollars-per-day quote; without one, the section shows a compact
  last-24-hours glance line (estimated spend where price-resolvable, plus
  token count).
- Privacy-safe Claude endpoint diagnostics (window presence and utilization).
- Initial dockless multi-provider usage HUD, summoned with Control-Option-Command-L.
- One section per installed CLI — Codex, Claude Code, and Mistral Vibe — with
  absent CLIs shown as "not detected" and per-provider failure isolation.
- Utilization meters and renewal countdowns for every provider's windows.
- Estimate labeling: values that are local estimates or approximations are
  always visibly labeled, never presented as authoritative.
- Codex section: weekly allowance, credits, reset passes, and an optional
  five-hour limit line.
- Claude Code section: subscription utilization with renewal times when signed
  in; labeled local estimates from session logs otherwise.
- Mistral Vibe section: local token aggregates with an estimated cost line only
  when model prices resolve.
- Per-provider preferences in the right-click menu, persisted across
  restarts, with stale and last-updated captions per section.
- Warning menu-bar fallback with Show HUD, Retry Shortcut, and Quit when
  hotkey registration fails.

Requires macOS 15 or later. Codex and Claude usage endpoints are undocumented
and may change. Updates are installed manually.
