# Confirm authoritative Codex usage source

Status: ready-for-human

## Problem

TokenStats cannot show Codex as a supported **Coding Agent** until it has an authoritative, safe-to-poll usage source. The current Claude Code implementation relies on a confirmed usage endpoint; Codex must meet the same trust bar before any `CodexUsageProvider` or normal usage UI is built.

## Scope

- Use a stock official Codex CLI for discovery; do not rely on a customized local build.
- Capture the Codex auth and usage/rate-limit traffic needed to identify the authoritative usage source.
- Document the observed CLI version, capture date, auth flow, endpoint/body/header shape, and safety-to-poll conclusion in `docs/codex-integration.md`.
- Decide whether the observed data maps to TokenStats **Usage Windows** or needs a different domain concept.
- Update `docs/adr/0002-codex-usage-via-independent-oauth.md` if discovery changes the feasibility or design constraints.

## Out of Scope

- Building `CodexUsageProvider`.
- Adding Codex to the normal popover/menu-bar usage UI.
- Reusing, refreshing, or mutating `~/.codex/auth.json`.
- Making synthetic Codex requests unless discovery proves they are read-only/no-op and do not consume meaningful quota or mutate conversation state.

## Acceptance Criteria

- `docs/codex-integration.md` contains enough evidence for a future implementation issue to know the exact auth and usage contract, or explicitly records why no safe authoritative source exists.
- Discovery evidence includes the stock Codex CLI version, capture date, command/action performed, redacted request URL/method/headers relevant to usage, redacted response headers/body fields relevant to limits, whether a refresh token was used or rotated, and a safety-to-poll conclusion.
- Repo docs do not store access tokens, refresh tokens, cookies, auth codes, full prompts, or other sensitive capture material.
- Codex remains absent from the normal usage UI until that evidence exists.
- Any follow-up provider/UI issue can point to this discovery document instead of redoing traffic capture.

## Comments
