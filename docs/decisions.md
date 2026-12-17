# Decisions

Durable, project-specific decisions. Newest first.

---

## 2026-12-17 — Keep previous Claude limits through empty status line updates

Concurrent Claude sessions can overwrite the same file. An idle session repeatedly
saved no limits between writes from an active session. If the file is empty of
active limits, check again after scanning local logs. Keep any unexpired gauges
from the last observed status line reading with their original save time and an
account warning. History records the actual fallback observation. A valid partial
reading replaces all previous gauges. Never fill gaps from another reading.

Claude supplies no reliable account identity. Turning Claude off also clears the
HUD's cached section and invalidates pending refreshes. This changes the earlier
disable behavior. Usage history and independently written snapshots stay intact.

## 2026-12-12 — Use local Claude Code status line limits

Repeated Keychain prompts made the Claude OAuth reader disruptive. The cause remains
unconfirmed. Remove that credential lookup and the Claude network request entirely,
including retries. This supersedes the Claude source, sign-in advice and Fable choices
from October 29, November 6 and November 12. It does not change Codex or Vibe.

Use the first local snapshot with any active window, preferring explicit capture over
Nudge. Never combine snapshots or infer an account. Nudge's file layout is an observed
convention. The optional [capture setup](../01_Project/Resources/Help/help-claude-code.md)
works independently of Nudge and retains only percentages and reset times. The user
owns installation and removal. Disabling the HUD provider stops reads only.

The [status line](https://code.claude.com/docs/en/statusline) can omit either limit.
It offers no separate Fable allowance or measurement timestamp. Save time can change
while idle and other devices' activity may lag. Hide expired gauges immediately.
Keep labeled local estimates and past history. Suppress obsolete cached gauges and
sign-in advice on upgrade. Preserve existing refresh triggers and record snapshot
observations with unknown identity separately from old endpoint data.

---

## 2026-12-09 — Local refresh history with explicit measurement boundaries

**Context:** the user wanted Codex credits visible without expanding, then both observed credit
spending and a spending budget, followed by history for all displayed provider data so future
calculations have more evidence than the latest snapshot.

**Choice:** keep a saved off-by-default collapsed-credit checkbox. Show estimated last-hour/day
credit spending and the projected hourly/daily budget until weekly reset in expanded detail.
Record each existing provider refresh in local versioned JSON: successful normalized snapshots,
unformatted numeric metrics, source/estimate flags, observation/source timestamps and trigger.
Failure events contain no copied stale section. Retain up to 30 days on provider refresh, capped
at 10,000 entries per provider. Keep existing polling behavior unchanged.

**Alternatives considered:** retain only latest values (insufficient history); add background
polling (additional requests outside the requested panel-triggered workflow); store raw API
responses (unnecessary data exposure); infer identity or parse localized labels (unsafe basis
for comparison). The existing Codex numeric observation store is retained for the already
accepted spending calculation, with retention aligned to 30 days.

**Rationale:** preserve useful evidence without credentials or raw response payloads, and keep
provider failures isolated. Mark source/account changes, reset/top-up/counter/budget boundaries,
failed-refresh gaps and clock rollback rather than treating every delta as consumption. Hash the
stable Codex account identifier. Claude's reader exposes no stable account ID, so its identity
remains explicitly unknown. Local logs describe this Mac's files, not a billing account.

**Consequences:** credit spending is an estimate based on evenly distributed balance drops;
top-ups and sparse readings can conceal usage. Partial coverage is labeled. Budget is arithmetic,
not a claim that credits expire at weekly reset. Corrupt/new-schema archives are preserved and
logging failure does not block the HUD. History collection prepares future trends; no history
chart or new cross-provider forecast is included. User accepted both feature builds; final code
review, full test run and release distribution gates remain open.

---

## 2026-11-15 — HUD hover tips: own tip panel instead of `.help`; no bars that repeat a gauge

**Context:** after the pace gauge moved countdown and pace into tooltips, no tooltip appeared
anywhere in the HUD. The HUD is a `.nonactivatingPanel`, so the app is almost never active while
it is on screen, and AppKit tool tips (SwiftUI `.help`) are only shown for the active app. The
user confirmed it: with Settings open (app active) the tooltip appeared.

**Choice:** `.hoverTip(_:)` (`HoverTip.swift`) — a click-through overlay `NSView` with an
`.activeAlways` tracking area feeds one `HoverTipController`, which shows a borderless,
non-activating, mouse-ignoring panel after 0.6 s; innermost (smallest) hovered area wins; text
updates live; click/scroll suppresses until the pointer leaves; the HUD dismisses it on hide;
VoiceOver reads the text as a hint. All four HUD `.help` uses replaced. Separately (user choice),
the expanded section shows bars only for meters without a gauge — the gauge already shows them.

**Alternatives:** keep `.help` and accept tips only while Settings/Help is open — rejected, hover is
now the only place for countdown and pace; activate the app on hover — would steal focus from the
user's frontmost app, against the HUD's design; a `.popover` — anchors to and activates differently,
heavier for plain text; SwiftUI `.onHover` + overlay — the panel sizes to its content, so an
overlay would clip or resize the HUD.

**Consequences:** tips appear while the app is inactive (user-confirmed, build 3); an area that
appears under a resting pointer shows its tip only after the next mouse move; `ImageRenderer`
fixtures turn tips off via `hoverTipsEnabled`; future HUD tooltips must use `.hoverTip`, not `.help`
(Settings and other normal windows can keep `.help`).

---

## 2026-11-14 — Pace gauge replaces the headline bar (branch `feature/pace-gauge`)

**Context:** a headline showed usage left ("68% left") and a countdown, but not how much of the
window was left, so pace had to be worked out in the head. The user asked for the time share, then
proposed a two-layer circle.

**Choice:** each headline is a gauge — outer ring = usage left, inner pie = time left, both anchored
at 12 o'clock and running down clockwise (the spent part opens like a clock hand). The ring is
orange when the shown usage percent is below the shown time percent (whole-percent comparison so the
colour agrees with the numbers), otherwise accent; sub-meters (Fable) use purple. Visible: gauge,
percent left, window name. On hover: countdown with "(N% time left)", reset date/time, per-day
quote, pace verdict. Countdowns everywhere append "(N% time left)" when the window length is known.
Window length is a model field (`SectionHeadline.windowDuration`): 5 h and 7 d for Codex/Claude, the
real budget-month length for Vibe; deadline rows borrow it from the same-label headline. Fable label
shortened to "Fable".

**Alternatives:** text only ("Resets in 3d 12h 0m (50% time left)") — kept as the hover/expanded
text, not the glance; a pace tick on the linear bar — same information, less striking, not chosen;
showing time elapsed — rejected so both shares read as "left"; Fable as an indented or full-size
row — the user preferred it beside the 7-day gauge.

**Consequences:** old caches decode without a length (ring only until refresh); the
countdown formatter moved to `ResetWindow` and is unit-tested; tooltips are per gauge (open issue:
none showed in the second build — see 2026-11-14 session Resume; resolved 2026-11-15, see above).

---

## 2026-11-12 — 0.3.0: Sparkle updates, one headline per limit window, Fable allowance

**Context:** updates were manual; Claude's 7-day limit was a grey caption under the 5-hour headline;
the claude.ai usage page shows a Fable allowance and limit resets this app did not. Full decision
text (D1–D11) and evidence: `docs/plans/2026-11-12-v0.3.0/IMPLEMENTATION_PLAN.md` → Scope decisions;
research in `research/findings.md`. D2, D4, D10 and D11 were confirmed by the user.

**Choice:**
- **Feed (D1):** `SUFeedURL` = raw GitHub `appcast.xml` on `main`; enclosures are the notarized DMGs
  on GitHub Releases; `sparkle:version` is the build number; release notes link to the Release page.
  The feed is production — an item is added only after its DMG is live, and the previous release's
  item is kept so a feed is never empty.
- **Key (D2):** an EdDSA key of this app's own (`generate_keys --account LLM-UsageStatus`, login
  Keychain), exported once to `99-AUTH`; public key and import steps in `docs/sparkle-signing.md`.
- **Checks (D3):** automatic daily checks with no first-launch prompt; install only after the user
  accepts; no system profiling. **UI (D4):** Check for Updates… after Settings… in both menus and a
  Settings **Updates** section (AppKit controls). The updater never starts under XCTest.
- **Version and plist (D5, D6):** 0.3.0 build 300; the Sparkle keys live in a committed partial
  `Resources/Info.plist` merged with the generated one, because `INFOPLIST_KEY_` drops them.
- **Package and pipeline (D7, D8):** Sparkle pinned `exactVersion: 2.10.1`; `scripts/sign-app.sh`
  signs inside-out (XPC services, Autoupdate, Updater.app, framework, app), `--deep` only to verify;
  zips use `ditto --sequesterRsrc`; `scripts/make-appcast-item.sh` signs the DMG and inserts or
  replaces one item per version.
- **Headlines (D9):** `ProviderSection.headlines` in display order (shorter window first), each with
  a stable id and optional sub-meters; the Codex 5-hour toggle hides only Codex's 5-hour headline;
  the 0.2.2 cache format still decodes.
- **Fable and limit resets (D10):** the Fable allowance is the `limits[]` row with `kind`
  `weekly_scoped` and a Fable scope, shown as a sub-meter of the 7-day headline. The "Limit resets"
  inventory is deferred (Backlog #16): it is served only to requests presenting as the Claude CLI.
- **Hygiene (D11):** tests delete the empty preference plists they leave behind; zero compiler
  warnings.

**Alternatives (as recorded in the plan):** sharing syncthingStatus's key in the default `ed25519`
account (not chosen: a loss or compromise would touch both apps); Sparkle delta updates and silent
installs (out of scope); presenting the app as Claude Code to read limit resets (a product decision,
deferred to Backlog #16).

**Consequences:** every release adds an appcast item after the DMG is live (`docs/homebrew.md`
step 3), signed with the key that must never be lost; the cask is `auto_updates true`, so
`brew upgrade` skips copies Sparkle already moved ahead. The Fable meter depends on an undocumented
response field and disappears without a log line when Claude stops sending it.

---

## 2026-11-12 — Open source, GitHub Releases and an in-repo Homebrew tap

**Context:** 0.2.2 shipped as a notarized DMG on the apps website only, from a private repo, while
the website and LICENSE already claimed MIT. The user wanted the app "published" the way
syncthingStatus is.

**Choice:**
- The repo is public with its **full history**. A full-history scan (2026-11-12) found no keys,
  tokens, passwords or credential files. Exposed and accepted: local `/Users/sim` paths, the Team ID
  (already in every signed binary) and the notary key ID (no issuer, no `.p8`).
- Each release is a **GitHub Release** on a `vX.Y.Z` tag at the exact source commit, with the
  versioned notarized DMG. The website keeps serving its own copy of the same bytes via `dl.php`.
- **Homebrew:** the repo is its own tap (`Casks/llm-usagestatus.rb`; tap `xpycode/llm-usagestatus`),
  as in syncthingStatus. Current Homebrew requires `brew trust --cask` for third-party taps.
- **Sparkle (next, 0.3.0):** its feed will be `appcast.xml` in this repo, pointing at GitHub Releases.

**Alternatives:** a fresh single-commit public history (rejected: loses the honest dev record);
website-only downloads for the cask (rejected: a fixed URL whose checksum changes breaks installs
between updates); Mac App Store (rejected: the sandbox conflicts with reading other CLIs' files and
Claude Code's keychain item); Sparkle inside 0.2.2 (rejected: would void the accepted release).

**Consequences:** every release now updates GitHub, the cask, the website (and later the appcast)
together — procedure in `docs/homebrew.md`. Session logs and plans are public from now on.

---

## 2026-11-10 — 0.2.2: Vibe counting, layout-aware refusals, provider on/off

Plan: `docs/plans/2026-11-10-v0.2.2/IMPLEMENTATION_PLAN.md` (research in its `research/findings.md`).

- **D1 — Vibe all-time totals come from session snapshots.** Per session, `snapshot.session.tokenUsage`
  from the store's current generation, overridden by the newest complete `set_envelope` in the
  recovery journal segment; sessions without `tokenUsage` fall back to journal sums. The 24-hour and
  7-day windows stay journal-based (only journal rows carry timestamps) and stay labelled estimates.
  **Why:** the counters are cumulative and survive Vibe deleting old journal segments; journal sums
  dropped after rotation. Matched Vibe's own total exactly on this Mac (36 sessions, 0 mismatches).
- **D2 — Inclusive token semantics.** Cached tokens are inside input and reasoning tokens inside
  output; total = input + output; cost = (input − cached) × input + cached × cached + output × output.
  `cache_write_tokens` is not added (mistral-vibe `formats.py`: cached and cache-written input are
  part of the input). **Why:** 0.2.1 double-counted and charged cached tokens twice.
- **D3 — Child sessions fold into their root for the session count only.** Token and cost totals still
  sum every session, because a root's counter excludes its children. A child with a missing root
  counts as its own session; a child is priced by its own model, else its root's.
- **D4 — Layout-aware refusals live only in the recorder.** The recorder resolves reserved and system
  chords through `LayoutTranslator.current` (ASCII-capable layout, Command-specific map); the stored
  value is validated structurally only, so a layout switch never resets a saved shortcut. With no
  translator result, the US-position set applies. Supersedes the 0.2.0 "matched by US key position".
- **D5 — The Settings hotkey follows the layout.** Command plus the key that types `,`, re-registered
  on input-source change while the panel shows.
- **D6 — Providers can be turned off in Settings** (first section, three AppKit checkboxes, default on,
  `<id>.enabled`). Off means no section, no read or fetch, and no provider menu items; all-off is
  allowed and shows a hint. **Why:** user request; not reading a provider is also the privacy answer
  for people who do not use it.
- **Deferred:** the monthly budget counting only since the reset day, and refusing enabled system
  hotkeys (`CopySymbolicHotKeys`) — Backlog #14, #15.

---

## 2026-11-08 — Help, AppCitizenshipKit and FeedbackKit are vendored in-repo

**Choice:** `01_Project/HelpMenu/`, `01_Project/Vendor/AppCitizenshipKit/` and
`01_Project/Vendor/FeedbackKit/` are local copies wired in `project.yml` as path packages and linked
into the app target only. Provenance and the refresh procedure live in `01_Project/Vendor/README.md`
and `HelpMenu/VENDORED.md`. MarkdownUI is the only remote dependency (pinned `exact: "2.4.1"`).

**Why:** the citizenship repos are private and CI has no token; a path package keeps CI and a fresh
clone self-contained (same reasoning as the earlier ShortcutKit rejection). HelpMenu also needed
dockless-app fixes that upstream does not have yet.

---

## 2026-11-08 — Shortcut names come from the ASCII-capable keyboard layout

**Choice:** `HotKeyShortcut.displayName` names single-character keys (letters, top-row digits, ANSI
punctuation) with `UCKeyTranslate` against `TISCopyCurrentASCIICapableKeyboardLayoutInputSource`,
uppercased, falling back to the US name; non-character keys (F-keys, arrows, Space, Return, keypad…)
keep their spelled-out names. The hotkey binding (virtual key code) is unchanged.

**Why:** the *current* input source can be Cyrillic, Greek or an IME and yields non-Latin or no
names; the ASCII-capable layout is what macOS uses for Command chords and what KeyboardShortcuts and
MASShortcut use (0.2.0 plan, research R1). Backlog 11 had said "current keyboard layout".

---

## 2026-11-08 — Settings window: own hotkey code, self-managed window, three sections

**Choice:** Hotkey rebinding extends the app's own `GlobalHotKey` (multiple ids, configurable
chord) with a small AppKit recorder, instead of adopting the fleet's ShortcutKit package. The
Settings window is a self-managed AppKit `NSWindow` (cookbook #71), not the SwiftUI `Settings`
scene. It holds exactly three sections (Startup, Shortcut, About); the 5-hour toggle and Vibe
budget stay in the right-click menu. Command-Comma is a second Carbon hotkey that exists only
while the panel is visible. Launch at login reads `SMAppService.mainApp.status` live (never a
stored mirror) and is withheld outside an Applications folder.

**Why:** ShortcutKit is a path package outside this repo, so GitHub CI (just made green) couldn't
resolve it. The SwiftUI Settings scene doesn't reliably front a window in a dockless app. The
panel never becomes key, so only a Carbon registration can see Command-Comma, and holding it
system-wide would take it from every other app. A login item registered from a build directory
or Downloads points at a path that breaks later.

**Consequences:** one more hand-rolled recorder in the fleet (revisit if zPackages gets a remote).
Plan: `docs/plans/2026-11-06-settings-window/IMPLEMENTATION_PLAN.md`.

---

## 2026-11-06 — Partial cost sums replace the all-or-nothing Vibe cost line; rate card goes multi-vendor

**Choice:** The Vibe section's cost line (and 24-hour glance line) sums sessions whose model price
resolves from the bundled rate card and labels the remainder: a partial sum renders as
`<priced total>+ · N sessions unpriced`, the glance as `≈ $X+`; a fully priced sum renders as today.
The budget percent-left headline still requires a fully priced sum — a floor would overstate the
money left, and a percent meter cannot carry the "+ · N unpriced" qualifier. When no used session
is priced, the row stays hidden (a "$0.00+" floor says nothing).

The rate card is renamed `MistralRateCard` → `VibeRateCard` and extended beyond Mistral models:
`zai-glm-5-3` added at Z.ai's published GLM-5.3 rates ($1.40 input / $0.26 cached / $4.40 output
per 1M tokens, verified 2026-11-06 against the vendor's pricing page via two independent
sources). This is the model this machine's Vibe sessions actually run, which is why the cost line
had disappeared entirely (Backlog 10).

**Why:** the all-or-nothing rule (any unpriced session suppresses the whole line) meant real
mixed-model usage showed no spend at all — the user rejected that on 2026-11-06 after the
post-notarization smoke test. A visibly labeled floor is honest under the project's estimate rule;
honest competitor pricing belongs in a Vibe-scoped rate card, not one named after a single vendor.

**Consequences:** pricing values are bundled literals that need hand-updating when vendors change
prices (record verification dates beside entries); unknown models still contribute to token counts
and the unpriced-session count, never to the sum. Reasoning tokens remain excluded from cost
(billed as part of output by vendors; they are counted separately in token rows).

---

## 2026-11-06 — Claude local fallback carries a glance line and sign-in-state hint

**Choice:** The Claude fallback (endpoint token missing/rejected/out-of-scope) now builds a
visible one-line glance — `Sign-in expired · N sessions · X tokens · 7 days`, or
`... · no local usage (7 days)` when the store is silent — estimate-labeled, shown collapsed and
expanded. The reason prefix maps from the closed `FetchError` cases, never raw error text.

**Why:** collapsed sections hide rows, and the fallback had no headline, so the degraded section
rendered nothing but its timestamp and looked broken — reported during the 2026-11-06 smoke test.
This stays inside the 2026-10-29 no-in-app-refresh decision: the app still never writes the
Keychain item; the hint only says why the section is local.

**Consequences:** the collapsed Claude section always shows its state; the token-staleness root
cause is unchanged and resolves only by running Claude Code.

---

## 2026-10-29 — No in-app Claude token refresh; stale tokens degrade to labeled local estimates

**Choice:** The app reads the Claude OAuth token from the Keychain item Claude Code owns but never
refreshes or writes it. When the stored access token is expired/rejected (usage endpoint 401), the
Claude section shows the labeled local-log fallback; the user refreshes the sign-in by running
Claude Code itself.

**Why:** the token's refresh flow is Claude Code's internal OAuth client and is undocumented;
implementing our own refresh would write to a Keychain item another app owns, risk invalidating
Claude Code's session, and couple this app to an unstable internal contract. The diagnosis
(2026-10-29) proved the read/decode/fetch path correct — HTTP 401 came from a stale stored token,
and the labeled fallback engaged exactly as designed, so the graceful degradation is the right
steady-state behavior.

**Consequences:** whenever Claude Code has not run recently, the HUD shows labeled local
estimates instead of subscription utilization (acceptable: values are visibly labeled, never
presented as authoritative). E1 includes an explicit check: run Claude Code once, then confirm
the section switches to endpoint utilization.

---

## 2026-10-29 — Open-question resolutions (from `/make-plan` research)

Researched by three subagents (web + local), evidence in `docs/plans/2026-10-29-multi-provider-hud/IMPLEMENTATION_PLAN.md` research annex.

### Claude: authoritative OAuth endpoint primary, local logs labeled fallback

**Choice:** The Claude section's primary source is the undocumented but widely verified
`GET https://api.anthropic.com/api/oauth/usage` (headers: `Authorization: Bearer <OAuth token>`,
`anthropic-beta: oauth-2025-04-20`), returning `five_hour.utilization/resets_at` and
`seven_day.utilization/resets_at` — the same data Claude Code's own `/usage` shows. The OAuth token is
read from the macOS Keychain items Claude Code maintains (service `Claude Code-credentials`, plus
per-install suffixed variants; verified present on this machine). If the token is unavailable
(Keychain denial, no sign-in), the section falls back to locally aggregated transcript tokens with
estimate labeling. Poll sparingly (refresh-on-open only; community reports 429s under frequent
polling).

**Why:** upgrades Claude from "estimates only" to the same authority tier as Codex; no plan-limit
baselines are encoded anywhere (none are officially published; community figures conflict).

### Claude: no hard-coded weekly window semantics

**Choice:** display `resets_at` from the endpoint; the local fallback shows a rolling 7-day token
aggregate labeled as an estimate. Never hardcode "weekly limit = X tokens" or a fixed reset cadence —
sources conflict (rolling vs account-anchored vs 72h cycles) and Anthropic publishes nothing.

### Vibe: tokens-only display, conditional cost line

**Choice:** the Vibe section shows token aggregates (input/output/cached) from the unified session
store. A derived cost line appears only when a complete price triple resolves for the model —
bundled updatable rate card for known Mistral models (from official pricing: Medium 3.5 $1.50/$7.50,
cached input 10% of input), config prices taking precedence — otherwise the line is hidden. No
allowance/quota framing (pay-per-token; Mistral has no self-serve usage API for standard keys).

### Vibe: unified session store only in v1

**Choice:** read only `~/.vibe/logs/session/unified/*/journal/*.jsonl` (store format
`mistral.vibe.unified-session-store/v1`). Legacy/older Vibe log layouts are out of scope.

### Hotkey: Control-Option-Command-L

**Choice:** `kVK_ANSI_L` with Control-Option-Command modifiers (L for LLM), fresh Carbon signature,
distinct from CodexUsageStatus's Control-Option-Command-X so both apps can run simultaneously.

### Architecture: normalized provider display model

**Choice:** per CUS architecture review: one hotkey toggles one panel; each provider service
conforms to a shared `Provider` protocol and produces a normalized section display model, keeping the
content view pure value-driven (the cleanest extension seams in CodexUsageStatus are the injected
fetch closure, the value-type content inputs, and the per-service generic error enums).

---

## 2026-10-29 — Build a new app instead of extending CodexUsageStatus

**Choice:** New app in this repository (`LLM-UsageStatus`); CodexUsageStatus stays untouched.

**Why:** A clean multi-provider architecture from the start (one `Provider` protocol, three
implementations) beats retrofitting a single-provider app; CodexUsageStatus remains a stable,
already-published utility. The proven parts (HUD panel, hotkey, Codex service) are reused as
reference implementations, not forked blindly.

**Alternatives rejected:** extending CodexUsageStatus in place (risks the working app, muddies its
identity); a web/status-bar tool (inconsistent with the established HUD UX).

---

## 2026-10-29 — Provider data sources and the honesty rule

**Choice:**
- Codex: `~/.codex/auth.json` bearer token + the undocumented Codex usage endpoint (as CodexUsageStatus does today).
- Claude Code: aggregate local transcripts `~/.claude/projects/**/*.jsonl`; no quota endpoint exists.
- Mistral Vibe: aggregate local session journals `~/.vibe/logs/session/unified/*/journal/*.jsonl`
  (verified format `mistral.vibe.unified-session-store/v1`, per-response `usage` objects).

**Rule:** Codex allowance numbers are authoritative; Claude and Vibe numbers are locally aggregated
usage and any limit framing is an estimate. Estimates are always visibly labeled; the panel never
presents a guess as an authoritative allowance.

**Why:** verified on 2026-10-29 by inspecting the actual files on this machine; Anthropic exposes no
subscription-limit endpoint and Mistral Vibe is pay-per-token with no allowance concept.

---

## 2026-10-29 — Zero-configuration for distributed users

**Choice:** The app reads files each CLI already maintains; no API keys, sign-ins, or configuration
inside the app. Distribution model identical to CodexUsageStatus: non-sandboxed, Developer ID
signed, notarized.

**Why:** any user of the three CLIs already has these files; setup cost for a new user is zero.
