# Authoritative vs Estimated

The providers expose different amounts of information, so not every number in the panel means the same thing.

## Authoritative

**Codex** allowance figures (weekly limit, credits, reset passes, and the optional 5-hour limit) come from Codex's own usage service. They are the provider's own numbers.

**Claude Code** gauges come from a local status line snapshot. A timer can save the same numbers again. **Previous limits** marks an earlier reading that may be out of date or belong to another account. Each gauge disappears at its reset.

## Estimated

- **Claude Code local fallback** — without a usable reading, the HUD can estimate sessions and tokens from local logs. These totals cannot tell you how much allowance remains.
- **Mistral Vibe** — Vibe has no usage service and no allowance. Every figure comes from local files on your Mac. Token totals count input plus output once (cached and reasoning tokens are already inside them), and sub-agent sessions count toward their parent session. Cost is estimated from a built-in price list, and a budget percent is an estimate based on that cost.

## How estimates are marked

Estimated values carry an **estimated** tag or an "(estimated)" suffix. A trailing "+" after an amount, such as "$4.20+", means the real total is at least that much because some sessions could not be priced.

The panel never shows an estimate as an authoritative allowance.
