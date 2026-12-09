<div align="center">
  <img src="github/icons/app-icon.png" alt="LLM Usage Status icon" width="128">
  <h1>LLM Usage Status</h1>
  <p>A dockless macOS HUD that shows usage for multiple LLM command-line tools — Codex, Claude Code and Mistral Vibe — in one panel, on a hotkey.</p>

  ![macOS](https://img.shields.io/badge/macOS-15%2B-blue)
  ![Swift](https://img.shields.io/badge/Swift-6.0-orange)
  ![License](https://img.shields.io/badge/license-MIT-green)
  ![Version](https://img.shields.io/badge/version-0.3.0-brightgreen)
  [![Download](https://img.shields.io/badge/Download-v0.3.0-blue?style=flat-square)](https://github.com/Xpycode/LLM-UsageStatus/releases/latest)
  [![Homebrew](https://img.shields.io/badge/Homebrew-Install-FBB040?logo=homebrew&logoColor=white)](#install-with-homebrew)
  ![Downloads](https://img.shields.io/github/downloads/Xpycode/LLM-UsageStatus/total?style=flat-square)

  <br><br>
  <img src="github/screenshots/panel.png" alt="The LLM Usage Status panel: Codex and Claude Code sections with pace gauges and a Fable gauge" width="386">
</div>

## What's New in Version 0.3.0

- **Automatic updates** — the app checks for a new version once a day and offers it in an alert;
  nothing installs until you choose **Install Update**. **Check for Updates…** is in the right-click
  menu, and Settings has a new **Updates** section.
- **Pace gauges** — each limit is a round gauge: the outer ring is usage left, the inner pie is time
  left, and the ring turns orange when you are behind pace. Hover a gauge for its countdown, reset
  time and pace verdict.
- **Claude's weekly limit gets its own headline** — the Claude Code section shows the 5-hour and the
  7-day limit as two headlines, each with its own gauge.
- **Fable allowance** — on plans where Claude reports a separate Fable allowance, a smaller gauge
  beside the 7-day gauge shows how much of it is left.
- **Codex 5-hour headline** — with **Show 5-hour limit** on, Codex shows the 5-hour limit as a
  second headline. The toggle no longer hides Claude's 5-hour meter.

See the [CHANGELOG](CHANGELOG.md) for every release.

## Why This Tool Exists

Each LLM CLI reports its usage differently: some through undocumented
endpoints, some only through local logs, and one has no usage API at all.
Checking each one separately means digging through files or settings you
cannot reach. LLM Usage Status collects what is available and shows it in a
single panel summoned by a global keyboard shortcut, so current utilization,
allowances, and renewal times are one keystroke away.

## Features

- One panel, one section per provider — Codex, Claude Code, and Mistral Vibe.
  A CLI that is not installed shows "not detected"; one provider failing never
  breaks the other sections.
- Pace gauges per limit (usage left against time left) with renewal countdowns
  and details on hover.
- Estimated values are always visibly labeled as estimates — the panel never
  presents a guess as an authoritative allowance.
- One headline per limit window: Claude Code shows its 5-hour and 7-day limits
  as two headlines, plus a Fable allowance gauge when Claude reports one.
- Per-provider preferences in a right-click menu, including the optional Codex
  5-hour headline; settings persist across restarts and update the open
  panel immediately.
- Refresh on open; a failed refresh retains the last successful values with a
  visible stale-data message and the last update time.
- Hotkey fallback: when the shortcut cannot be registered, a warning menu-bar
  item appears and offers Show HUD, Retry Shortcut, Settings, Check for
  Updates…, Help, and Quit.
- Settings window: turn each provider on or off, launch at login, a
  rebindable show/hide shortcut, automatic update checks, and the app's version.
- Automatic updates: a daily check, **Check for Updates…** in the right-click
  menu, and signed updates that install only after you accept them.
- A provider that is turned off is hidden from the panel and never read — no
  file, Keychain or network access for it.
- Shortcut names follow your keyboard layout: on a German layout a chord
  recorded on the key labelled Z reads "Z", not the US "Y". Function, arrow,
  and other special keys keep their spelled-out names.
- Built-in Help window with searchable topics, plus Send Feedback… and Leave a
  Tip in the right-click menu.

## Screenshots

Captured from the running app; the Mistral Vibe section is not shown.

<p align="center">
  <img src="github/screenshots/codex-expanded.png" alt="Codex section expanded: weekly gauge, credits, reset passes and countdowns" width="380">
  <img src="github/screenshots/claude-expanded.png" alt="Claude Code section expanded: 5-hour and 7-day gauges, Fable gauge and countdowns" width="380">
</p>

## Quick Start

Press **Control-Option-Command-L** anywhere to toggle the panel. Clicking
anywhere else dismisses it; drag the panel to move it. Opening the panel
refreshes usage. Right-click the panel for section preferences, Settings,
Check for Updates…, Help, Restart, Send Feedback…, Leave a Tip, and Quit.

### Codex credit tracking (unreleased)

In Settings → Providers, **Show Codex credits when collapsed** keeps the balance
visible without expanding the card. The choice is saved and defaults to off.
Expand Codex for estimated credits spent in the last hour and 24 hours, plus an
hourly/daily spending budget until the weekly reset. The budget is a projection,
not a statement that purchased credits expire or renew at that reset.

Spending starts with new observations and updates when usage refreshes (normally
when the panel opens). Balance drops are spread evenly between readings; partial
coverage is shown. Top-ups/refunds and gaps over a day leave unmeasured intervals,
and top-ups between readings can hide spending. These are estimates, not billing
records. History is kept locally for up to 30 days of observations and resets
when the Codex account changes.

### Local usage history (unreleased)

Every provider refresh records its result locally: a successful refresh saves the full
section (including expanded details, numeric gauges, resets and estimate labels), with
unformatted numeric quantities and source information alongside it. Failures are separate
events without copied stale values. Each record distinguishes the observation time from
the timestamp of the underlying data and identifies why the refresh happened.

History is kept for up to 30 days, pruned when that provider refreshes, with a limit of
10,000 events per provider. There is no background polling. Account/source changes,
resets, top-ups, decreasing cumulative counters and budget changes are flagged so they
can be excluded from future trend calculations. Codex uses a hashed account scope;
Claude's current endpoint reader exposes no stable account ID, so identity is explicitly
unknown. Local-log totals describe this Mac's logs, not a billing account.

This records data for later trends; it does not add a history chart or new cross-provider
rate forecasts. The existing Codex credit estimates continue to use numeric balance
observations. Corrupt or newer-format history files are left untouched and failures to
save history do not prevent the HUD from displaying fresh values.

### Settings

Open Settings from the panel's right-click menu, or press **Command-Comma**
while the panel is showing (the app does not take Command-Comma from other apps
while the panel is hidden). Command-Comma follows the keyboard layout: it is
Command plus whichever key types a comma, on AZERTY too. Changes apply
immediately; Escape or Command-W closes the window.

- **Providers** — one checkbox each for Codex, Claude Code, and Mistral Vibe,
  all on by default. A provider that is off has no panel section, no refresh,
  and no right-click items (Show 5-hour limit hides with Codex, Set Vibe
  Monthly Budget… with Vibe). With all three off the panel says so. Turning
  one on while the panel shows brings it back and refreshes it.

- **Launch at login** — shows the real state from macOS, including changes made
  in System Settings → General → Login Items. If macOS asks for approval, the
  window offers **Open Login Items…**. The option is available only when the app
  runs from an Applications folder; elsewhere (a build folder, Downloads, a disk
  image) it is disabled with the reason.
- **Shortcut** — click the field and press a new chord. It must include Command
  or Control; Command-Comma is reserved, and standard Command chords such as
  Command-C or Command-Space are refused. The check follows the keyboard
  layout: on German QWERTZ the key labelled Z is refused with Command and the
  key labelled Y is accepted. The ISO key next to Left Shift can be used. A
  chord another app already holds is refused and the previous shortcut keeps working. **Reset to Default** restores
  Control-Option-Command-L. The shortcut persists across restarts.
- **Updates** — **Check for updates automatically** (on by default) runs one
  check a day. **Check for Updates…** checks now, and the line below says when
  the last check ran (or "Never checked").
- **About** — name, version and build number.

Shortcut names (in the recorder, the panel footer, and the warning menu) use
the keycap letters of your current keyboard layout, and an open recorder
updates when you switch layouts. With a non-Latin input source such as Russian,
names come from your last Latin layout. Only the name changes — the shortcut
itself stays bound to the same physical key.

### Help, Feedback, and Tip

- **LLM Usage Status Help** — in the right-click menu (and in the warning
  menu-bar item). Opens a Help window with topics in a sidebar and search.
  Escape or Command-W closes it; Command-? reopens it while Help or Settings is
  in front.
- **Send Feedback…** — opens a short form. Your message (and the email address,
  only if you enter one) is sent to the developer's feedback server together
  with the app version and macOS version, only when you submit. No logs, usage
  data, or credentials are attached.
- **Leave a Tip** — opens the developer's tip page in your default browser.

### What each section shows

- **Codex** — weekly allowance and its renewal countdown, credits, available
  reset passes, and an optional 5-hour limit headline.
- **Claude Code** — when you are signed in, two headlines (5-hour limit and
  7-day limit) with percent left, pace gauges and renewal countdowns, and a
  smaller Fable allowance gauge beside the 7-day gauge when Claude reports one;
  otherwise, labeled local estimates computed from your session logs.
- **Mistral Vibe** — pay-per-token usage with no usage API: sessions, token
  totals (input plus output; cached and reasoning tokens are inside those and
  not counted twice) and an estimated cost line only when model prices
  resolve. The all-time total comes from Vibe's own per-session counters, so
  it matches Vibe and survives log rotation; sub-agent sessions fold into the
  session that started them. The cost is an estimate, not a bill.

## Requirements

- macOS 15 or later
- At least one of: Codex, Claude Code, or Mistral Vibe (detected
  automatically; endpoint data additionally requires being signed in)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) and Xcode, only when
  building from source

## Installation

### Updates

The app checks for a new version once a day. When one is available, an alert offers it with its
release notes; **Install Update** downloads the notarized disk image from GitHub Releases,
verifies its signature, replaces the app and relaunches it. Nothing is installed until you accept. To check right away,
choose **Check for Updates…** in the right-click menu; to stop the daily check, untick **Check for
updates automatically** in Settings → Updates.

If you installed with Homebrew, the cask is marked as updating itself (`auto_updates`), so
`brew upgrade` leaves an app that has already updated itself alone. `brew upgrade --greedy` makes
Homebrew reinstall its own copy anyway.

### Install with Homebrew

With [Homebrew](https://brew.sh/) installed, add the project's own tap and install:

```sh
brew tap xpycode/llm-usagestatus https://github.com/Xpycode/LLM-UsageStatus.git
brew install --cask xpycode/llm-usagestatus/llm-usagestatus
```

If Homebrew refuses to load the cask from an untrusted tap, trust it once and repeat the install:
`brew trust --cask xpycode/llm-usagestatus/llm-usagestatus`.

To upgrade later:

```sh
brew update
brew upgrade --cask xpycode/llm-usagestatus/llm-usagestatus
```

This is the project's own tap, not a listing in Homebrew's official catalogue. You can inspect the
[cask definition](Casks/llm-usagestatus.rb); maintenance notes are in [docs/homebrew.md](docs/homebrew.md).

### Download

Download the notarized disk image from
**[GitHub Releases](https://github.com/Xpycode/LLM-UsageStatus/releases/latest)** or the
[apps site](https://apps.lucesumbrarum.com/dl.php?app=llm-usagestatus)
(macOS 15 or newer, Apple silicon and Intel).

SHA-256 of `LLM-UsageStatus-0.3.0.dmg`:
`29701e0cb31e86c7fbb85de88abbe462fb254dde814a14bd7b230b43999dd0b0`

1. Optionally check the download: `shasum -a 256 <file>` should print the value above.
2. Quit any older copy of LLM Usage Status normally.
3. Open the disk image and drag `LLM-UsageStatus.app` onto the Applications folder.
4. Launch it. No dock icon appears; the shortcut works immediately.

### Build from Source

```sh
git clone https://github.com/Xpycode/LLM-UsageStatus.git
cd LLM-UsageStatus/01_Project
xcodegen generate
xcodebuild -project LLM-UsageStatus.xcodeproj -scheme LLM-UsageStatus -configuration Release -destination 'platform=macOS' build
```

The unit-test target is app-hosted: running tests launches the application
briefly and registers its global hotkey. Building with the commands above only
compiles.

## Privacy and Data Sources

The app reads only local files owned by each CLI (`~/.codex/auth.json`,
`~/.claude/projects/**/*.jsonl`, the Vibe session store under
`~/.vibe/logs/session/unified/`) plus the Codex and Claude usage endpoints. Tokens are read in memory and sent
only as authentication headers to their own usage service. The update check
fetches this project's release feed (`appcast.xml`) from GitHub once a day
while automatic checks are on, and whenever you choose Check for Updates…; the
request names the app and its version and sends no system information. An
update is downloaded from GitHub Releases only after you accept it. The only
other outgoing request is a feedback message you submit yourself through Send
Feedback…. No credentials or telemetry are logged, stored, or transmitted
elsewhere;
sandboxing is disabled so the app can read these user-owned files outside an
app container. A provider turned off in Settings is not read at all. Saved
locally: which providers are on, the per-provider display toggles, the Vibe
budget, the shortcut, window positions, and the last-seen usage values for
each provider (`~/Library/Application Support/LLM-UsageStatus/last-sections.json`,
so a relaunch can show them with their timestamps; no credentials). Codex credit
observations (balances, timestamps and a hashed account scope) are also stored in
`codex-credit-history.json` in the same folder; no raw account IDs or tokens. Full provider
observations are stored in the `history` subfolder (`codex.json`, `claude.json`, `vibe.json`).

## Caveats

- The usage endpoints used by Codex and Claude Code are undocumented and may
  change without notice; fields may become unavailable. The panel labels such
  windows as unavailable rather than guessing.
- This is a display-only utility: it never buys credits, redeems passes, or
  mutates any CLI's state.

## Architecture

```
LLM-UsageStatus/
├── 01_Project/          # XcodeGen project
│   ├── Sources/
│   │   ├── App/         # Entry point, hotkey, panel controller, composition
│   │   ├── Features/    # Usage status views and preferences
│   │   └── Shared/      # Provider protocol, models, per-provider services
│   ├── Resources/       # Asset catalogs, Help topics, third-party notices, entitlements
│   ├── HelpMenu/        # Vendored Help window package (MarkdownUI)
│   ├── Vendor/          # Vendored feedback and tip packages
│   └── Tests/           # Unit tests mirroring source modules
├── Casks/               # Homebrew cask (this repository is its own tap)
├── scripts/             # Release build, signing, notarization and appcast scripts
├── appcast.xml          # Sparkle update feed (served from main)
└── .github/workflows/   # CI: build + test on push
```

Every provider implements the same `Provider` protocol; the HUD renders one
section per provider, so adding a provider is a contained change.

## Troubleshooting

### Problem: Nothing appears when pressing the shortcut
**Solution:** Another application may own the shortcut (Control-Option-Command-L
by default). A warning menu-bar item appears in that case; free the shortcut in
the other app and choose Retry Shortcut, or pick a different shortcut in
Settings. The item disappears once registration succeeds.

### Problem: A section shows "not detected"
**Solution:** The CLI is not installed, or its local data files are missing.
Install the CLI and use it once; the section populates on the next refresh.

### Problem: "An error occurred in retrieving update information"
**Solution:** The update feed on GitHub could not be reached. Check your
network connection and choose Check for Updates… again later; the app keeps
working normally in the meantime.

### Problem: Values are stale or marked as estimates
**Solution:** Endpoint-backed data refreshes when the panel opens; if a refresh
fails, prior values are retained and marked stale. Claude and Mistral sections
label local estimates explicitly whenever endpoint data is unavailable — this
is expected behavior, not an error.

## Contributing

Bug reports and ideas are welcome — open an issue, or use Send Feedback… in the app.
Pull requests are welcome too; please run the tests before submitting.

## License

MIT. See [LICENSE](LICENSE). Third-party notices (MarkdownUI, NetworkImage,
cmark, Sparkle) ship in the app bundle as `ThirdPartyNotices.txt` and live in
`01_Project/Resources/Licenses/`.
