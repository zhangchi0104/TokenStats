# PRD: TokenStats MVP — Claude Code Usage Window menu-bar app

Status: ready-for-agent

## Problem Statement

When I'm working with Claude Code, I have no glanceable way to know how close I am to being rate-limited. I only find out I've hit my limit when Claude Code refuses to continue mid-task, and I have no idea how long until it resets. I want to see, at any moment, how much of my allowance I've used and when it comes back — without interrupting my work to ask.

## Solution

A macOS menu-bar app that always shows the percentage of my primary (5-hour) **Usage Window** consumed, right in the menu bar. Clicking the icon opens a popover anchored to it, showing both the 5-hour and weekly Usage Windows in detail — percent, a bar, and a countdown to reset — plus when the data was last refreshed. The MVP supports Claude Code only; the design leaves room for other **Coding Agents** later.

## User Stories

1. As a Claude Code user, I want to see the percentage of my 5-hour Usage Window consumed in the menu bar, so that I know at a glance whether I'm about to be rate-limited.
2. As a Claude Code user, I want the menu-bar number to be the 5-hour Usage Window specifically, so that I'm watching the limit most likely to interrupt me imminently.
3. As a user with a busy menu bar, I want the menu-bar item to be just an icon plus a short percentage, so that it doesn't crowd out my other status items.
4. As a user, I want to click the menu-bar icon and get a popover anchored to it, so that the details appear where I clicked.
5. As a user, I want the popover to show my 5-hour Usage Window as a percentage with a bar, so that I can read the exact state.
6. As a user, I want the popover to show my weekly (7-day) Usage Window too, so that I can see the secondary limit that also constrains me.
7. As a user, I want each Usage Window to show a countdown to reset ("resets in 2h 14m"), so that I can decide whether to wait it out.
8. As a user, I want the absolute reset time available as a secondary detail, so that I can plan my day around it.
9. As a user, I want to see when the data was last refreshed, so that I can trust the number I'm looking at.
10. As a user, I want a manual refresh control in the popover, so that I can force an update on demand.
11. As a user, I want the data to refresh automatically when I open the popover, so that clicking always shows current state without a second action.
12. As a user, I want the data to refresh automatically when my Mac wakes from sleep, so that a stale overnight number is corrected promptly.
13. As a user, I want the app to refresh roughly every 30 minutes in the background, so that the menu-bar number stays reasonably current without hammering the endpoint.
14. As a user, I want to sign in to Claude Code from within the app, so that it can read my authoritative usage figure.
15. As a user, I want the sign-in to use a paste-the-code flow (approve in browser, paste the code back), so that I can authenticate without a custom callback.
16. As a user, I want my credentials stored securely in TokenStats' own Keychain item, so that they're protected and isolated from my real Claude Code session.
17. As a user, I want TokenStats to never touch or rotate my actual Claude Code credentials, so that using TokenStats can't break my Claude Code login.
18. As a user who isn't signed in, I want the menu bar to show a neutral placeholder (not a fake number), so that I'm never misled.
19. As a user who isn't signed in, I want the popover to show a clear "Sign in to Claude Code" action, so that I know how to get started.
20. As a user, I want the app to keep showing my last-known percentage when a refresh fails, so that a transient network blip doesn't blank my display.
21. As a user, I want a clear staleness notice when data couldn't be refreshed ("Couldn't refresh · last updated 12m ago"), so that I know the number is old.
22. As a user, I want the app to never show a wrong number — only a fresh one or a disclosed-stale one, so that I can always trust what I see.
23. As a user, I want my last-known usage to persist across app restarts and reboots, so that I see something meaningful immediately on launch instead of an empty state.
24. As a user, I want the persisted number shown with its true age on launch, so that an old value after a reboot is clearly marked stale.
25. As a user, I want the app to live only in the menu bar with no Dock icon, so that it stays out of my way.
26. As a user, I want the app to gracefully handle a missing Usage Window in the response (e.g. only `five_hour` present), so that it never crashes on partial data.
27. As a user whose access token has expired, I want the app to refresh it silently using the refresh token, so that I stay signed in without re-authenticating.
28. As a user, I want a Quit control in the popover, so that I can exit the app.
29. As a user, I want to optionally launch the app at login, so that my usage is always visible (acceptable as a fast-follow).
30. As a future user of another Coding Agent, I want the app's architecture to accommodate additional agents, so that support can be added without a rewrite.

## Implementation Decisions

**Core concept (glossary).** The central concept is the **Usage Window** — a rolling metering period. Claude Code exposes two: `five_hour` (primary) and `seven_day` (weekly, secondary). The term **Session** is reserved for a Claude Code conversation and must never be used for the 5-hour period. Note Claude Code's own UI calls these "session limit" / "weekly limit" — we deliberately do not adopt "session limit." See `CONTEXT.md`.

**Data source (ADR-0001).** Authoritative usage comes from the OAuth usage endpoint, `GET https://api.anthropic.com/api/oauth/usage` with a bearer token. Local-file token estimation and reusing Claude Code's stored credentials were both rejected. Details (unofficial, verify empirically) in `docs/claude-code-integration.md`.

**Usage response contract** (to confirm on first authenticated call):
```jsonc
{
  "five_hour": { "utilization": 0.42, "resets_at": 1716800000 },
  "seven_day": { "utilization": 0.18, "resets_at": 1717200000 }
}
```
- `utilization` is a fraction 0..1 → ×100 for percent.
- `resets_at` is Unix epoch **seconds** → ×1000 for a Date.
- Both blocks optional; handle either being absent.

**Authentication (ADR-0001).** TokenStats performs its **own** independent OAuth login (not credential reuse). Browser-based authorization-code + PKCE (S256), paste-the-code flow. `client_id` `9d1c250a-e61b-44d9-88ed-5944d1962f5e`; authorize via the Claude.ai flow; token exchange + refresh (`grant_type=refresh_token`) at the Console token URL; redirect URI is the code-display callback. Tokens stored in TokenStats' own Keychain item. Subscription (Pro/Max) usage is behind the Claude.ai flow, not the Console/API-key flow.

**Module breakdown.** Logic lives in deep, pure modules behind thin I/O shells:

- **`UsageProvider`** — the thin seam (protocol) the rest of the app talks to. Returns a normalized list of Usage Windows `{ label, percentConsumed (0–100), resetAt }`. The UI never depends on Claude Code specifics.
- **`ClaudeCodeUsageProvider`** — sole conformer for the MVP. Performs the authenticated GET and delegates parsing.
- **`UsageSnapshotParser`** — pure: raw usage JSON → normalized `[UsageWindow]`. Fraction→percent, epoch→Date, optional-block handling.
- **`OAuthFlow`** — pure helpers: PKCE verifier/challenge generation, authorize-URL construction, token-response parsing. Browser-open and network POST are a thin shell around it.
- **`KeychainTokenStore`** — thin I/O wrapper storing/loading TokenStats' own access + refresh tokens; silent refresh on expiry.
- **`RefreshPolicy`** — pure decision function: given (last-fetch time, trigger ∈ {timer, wake, popover-open, manual}, last error), decide fetch-now vs wait and the next interval, with exponential backoff on error only. Base interval 30 minutes.
- **`AppStateReducer`** — pure mapping of events (fetch succeeded/failed, signed out, loading) to the UI state machine: **signed-out**, **loading**, **fresh**, **stale-disclosed**. Drives both menu-bar label and popover.
- **`LastKnownUsageStore`** — `UserDefaults` persistence of the last snapshot (windows + timestamp) for instant display on launch.
- **UI shell** — SwiftUI `MenuBarExtra` with `.menuBarExtraStyle(.window)`. Menu-bar label = icon + 5-hour percent, monochrome (no threshold colors). Popover = both Usage Windows (percent + bar + reset countdown, absolute time secondary), last-updated/staleness line, manual refresh, account + Quit footer.

**App shell decisions.** `MenuBarExtra` (`.window` style) chosen over AppKit `NSStatusItem`+`NSPopover` for simplicity; the data/auth layer is fully decoupled so swapping the shell is a UI-only change. Set `LSUIElement` (agent app, no Dock icon). Launch-at-login via `SMAppService` is a fast-follow.

**Display decisions.** Menu bar shows only the 5-hour Usage Window percent as monochrome text + icon. Reset times are countdown-primary, absolute-secondary. On error/offline, keep showing the last-known percentage with a disclosed staleness notice; never blank to an error and never show a wrong number. When signed out, show a neutral placeholder + a sign-in action.

**Refresh decisions.** 30-minute background poll + refresh-on-popover-open + refresh-on-wake + manual button; exponential backoff applies only on error.

**Cleanup.** Delete the SwiftData template (`Item.swift`, default `ContentView`, the SwiftData `modelContainer` wiring in `TokenStatsApp`). No data store beyond Keychain (tokens) and `UserDefaults` (last-known usage).

## Testing Decisions

A good test here verifies **external behavior through a module's public interface**, not its internals: feed inputs, assert outputs. The high-value targets are the pure modules, which need no network, timers, or UI to exercise.

Modules to test (confirmed with developer):

- **`UsageSnapshotParser`** — given representative usage JSON, assert the normalized `[UsageWindow]`: correct percent (fraction×100), correct reset Date (epoch seconds), and graceful handling when `five_hour` or `seven_day` is absent or the payload is malformed.
- **`RefreshPolicy`** — given (last-fetch time, trigger, last error), assert the decision (fetch-now vs wait) and the computed interval/backoff. Covers: timer due/not-due, popover-open always fetches, wake fetches, manual fetches, error backoff growth and reset on success.
- **`AppStateReducer`** — given a starting state and an event, assert the resulting UI state. Covers transitions into and out of signed-out, loading, fresh, and stale-disclosed (including "fetch failed but we have a last-known value" → stale-disclosed, not blank).

Not unit-tested for the MVP: `OAuthFlow`, formatters, `KeychainTokenStore`, `ClaudeCodeUsageProvider`, and the UI shell (the I/O and presentation layers — verified manually / via the first authenticated call).

Prior art / framework: use **Swift Testing** (`import Testing`, `@Test`, `#expect`) as in the existing `TokenStatsTests` target — not XCTest.

## Out of Scope

- Any Coding Agent other than Claude Code (architecture accommodates them; no implementation).
- API-key / dollar-spend usage model (this MVP targets subscription Usage Windows behind the Claude.ai flow).
- Threshold/warning colors in the menu bar or popover (explicitly monochrome).
- Notifications/alerts when approaching a Limit.
- Idle-adaptive polling (fixed 30-min interval + triggers only).
- Custom URL-scheme OAuth callback (paste-the-code only).
- Rich settings/preferences UI beyond account + Quit.
- Per-model breakdowns (`seven_day_opus` / `seven_day_sonnet`) and `overage` — only `five_hour` and `seven_day` for the MVP.
- Historical usage graphs / trends.
- Launch-at-login is a fast-follow, not MVP-blocking.

## Further Notes

- The usage endpoint and OAuth parameters are **unofficial and undocumented**, reconstructed from the shipped Claude Code binary (see `docs/claude-code-integration.md`). They require one empirical confirmation (an authenticated GET once login works) before the exact field names are trusted, and may break if Anthropic changes them — accepted fragility per ADR-0001.
- The `UsageProvider` normalized shape is derived from a sample size of one (Claude Code) and may need revision when a second Coding Agent arrives; do not over-generalize it now.
- Reuse the staleness/last-updated line (already required) as the single channel for disclosing both age and refresh errors.
