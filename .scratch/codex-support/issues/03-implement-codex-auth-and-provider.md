# Implement Codex auth and usage provider from confirmed discovery

Status: needs-info

Depends on: `01-confirm-authoritative-codex-usage-source.md`, `02-refactor-to-multi-agent-state.md`

## Problem

Codex can only become a supported **Coding Agent** after `docs/codex-integration.md` records an authoritative, safe-to-poll usage source and confirmed auth flow. Implementation must use those observed facts rather than assumptions from local Codex files or guessed OpenAI endpoints.

## Scope

- Implement Codex OAuth using the confirmed parameters from `docs/codex-integration.md`.
- Store Codex tokens in a separate token entry from Claude Code.
- Implement `CodexUsageProvider` against the confirmed authoritative usage source.
- Parse confirmed Codex data into Usage Windows only if discovery shows it matches the Usage Window concept.
- Keep extra model-tier, plan-specific, overage, or non-window fields documented but out of the first Codex UI.

## Out of Scope

- Reusing, refreshing, or mutating `~/.codex/auth.json`.
- Making synthetic Codex requests unless discovery proves they are read-only/no-op and do not consume meaningful quota or mutate conversation state.
- Adding Codex UI sections beyond the minimum needed to exercise the provider in the multi-agent model.
- Inventing a Usage Window mapping for Codex data that does not actually provide trusted consumption and reset timing.

## Acceptance Criteria

- Codex sign-in is isolated from Claude Code sign-in.
- Codex token refresh cannot overwrite or invalidate Claude Code tokens.
- `CodexUsageProvider` returns trusted primary Usage Window data, and secondary data only if confirmed.
- If discovery proves no safe authoritative source exists, this issue remains blocked rather than implementing estimates.
- Tests cover Codex parsing against the confirmed response/header shape.

## Comments
