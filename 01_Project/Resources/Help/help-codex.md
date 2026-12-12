# Codex

The Codex section reads your Codex sign-in and asks Codex's usage service for your current allowance. Allowance values come from Codex; spending and budget calculations are estimates.

## What it shows

- **Weekly limit** — percent left, a countdown to the weekly reset and a gauge. This is the section headline.
- **Credits** — your credit balance. Enable **Show Codex credits when collapsed** in Settings → Providers to keep it visible without expanding. The choice is saved.
- **Reset passes** — how many reset passes are available, or "Unavailable".
- **Next reset-pass expiry** or **Earliest reported pass expiry** — when a pass expires, if Codex reports it.
- **5-hour limit** — optional, see below.

## Show 5-hour limit

Right-click the panel and choose **Show 5-hour limit** to add the 5-hour limit as a second headline, with its own gauge and percent left (countdown on hover), plus its reset countdown in the expanded section. A checkmark means it is on. Choose it again to hide it. The setting is remembered, and the open panel updates immediately. It only affects the Codex section; Claude Code shows its 5-hour limit whenever the snapshot includes that active window.

## If the section is empty

If it says "Not detected on this Mac.", Codex is not installed or you have not signed in to it. Sign in with Codex, then reopen the panel.

## Credit spending and budget

Expand Codex for estimated credits spent in the last hour and 24 hours, plus a per-hour/day budget until the weekly reset. The budget divides your remaining balance by time left; it does not mean purchased credits expire or renew at the reset.

Spending starts collecting on successful refreshes, normally when you open the panel. Drops are spread evenly between readings. Partial coverage shows minutes observed; top-ups/refunds and gaps longer than a day cannot measure spending. Top-ups between readings can hide spending. These estimates are not billing records. The section hover tip also includes spending, and the weekly gauge hover tip includes the budget.
