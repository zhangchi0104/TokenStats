# Refactor to multi-agent state without changing Claude Code behavior

Status: needs-info

Depends on: `01-confirm-authoritative-codex-usage-source.md`

## Problem

TokenStats currently has a Claude-only app model: one `AuthSession`, one `UsageProvider`, one `AppState`, one `LastKnownUsageStore` snapshot, and one global signed-out state. Codex support needs per-**Coding Agent** auth, freshness, refresh policy, token persistence, and last-known usage, but the existing Claude Code behavior must remain unchanged before Codex is added.

## Scope

- Introduce a `CodingAgent`-level abstraction for stable identity, display name, short menu label, auth session, usage provider, state, refresh metadata, and persistence identity.
- Keep `UsageProvider` as the narrower seam that fetches Usage Windows for one Coding Agent.
- Refactor app state so each Coding Agent owns its own signed-out/loading/fresh/stale/error state.
- Refactor refresh scheduling to use one app-level scheduler while evaluating refresh policy separately per Coding Agent.
- Persist last-known usage per stable agent ID.
- Store OAuth tokens in separate entries per stable agent ID.
- Preserve Claude Code as the only available Coding Agent in the normal UI until Codex implementation is ready.

## Out of Scope

- Implementing Codex auth or `CodexUsageProvider`.
- Showing Codex in the normal usage UI.
- Changing Claude Code OAuth parameters, endpoint parsing, refresh cadence, or signed-out behavior.

## Acceptance Criteria

- Claude Code sign-in, refresh, stale disclosure, sign-out, and last-known restore behavior match the current app behavior.
- The menu bar output remains the current Claude-only output when Claude Code is the only available Coding Agent.
- Signing out one Coding Agent clears only that agent's token and last-known snapshot.
- One agent's refresh failures/backoff cannot block another agent's refresh policy.
- Existing Claude Code parser/reducer/refresh tests still pass, with new or updated tests covering per-agent state boundaries.

## TDD Plan

Proceed in vertical slices. Do not write all tests up front.

1. Menu-bar summary tracer bullet: with only Claude Code available and fresh, the menu-bar text remains today's single Claude Code percentage.
2. Multi-agent menu-bar behavior: with Claude Code and Codex both available and fresh, the menu-bar text renders separate primary Usage Window readings such as `C: 24% X: 12%`.
3. Menu-bar availability behavior: signed-out or unsupported agents do not reserve placeholder slots; all signed out falls back to the neutral placeholder.
4. Per-agent state behavior: fetch success, fetch failure, loading, stale disclosure, and sign-out affect only the targeted Coding Agent.
5. Per-agent persistence behavior: last-known usage save/load/clear is isolated by stable Coding Agent ID.
6. Per-agent refresh behavior: one Coding Agent's failure count/backoff does not affect another Coding Agent's refresh decision.

## Comments
