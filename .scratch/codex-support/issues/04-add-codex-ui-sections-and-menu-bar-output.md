# Add Codex UI sections and compact menu-bar output

Status: needs-info

Depends on: `02-refactor-to-multi-agent-state.md`, `03-implement-codex-auth-and-provider.md`

## Problem

After Codex has a confirmed provider and per-agent state exists, TokenStats should show Claude Code and Codex as separate **Coding Agent** sections and compact menu-bar readings without aggregating their usage.

## Scope

- Add separate popover sections for Claude Code and Codex in fixed order: Claude Code first, then Codex.
- Show full names in the popover, auth buttons, errors, docs, and tests.
- Show compact menu-bar labels only in the menu bar: `C` for Claude Code and `X` for Codex.
- Render side-by-side trusted primary Usage Window readings as `C: 24% X: 12%` when both are available.
- Show only available trusted readings in the menu bar; do not reserve `X: --` for signed-out or unsupported Codex.
- Keep stale percentages visible in the menu bar while disclosing stale state inside the relevant agent section.
- Provide per-agent refresh controls, with optional global refresh for all signed-in available agents.

## Out of Scope

- Aggregating Claude Code and Codex usage into one percentage.
- Sorting agents by usage, freshness, sign-in state, or availability.
- Showing model-tier, plan-specific, overage, or other extra Codex fields in the first Codex UI.
- Showing Codex in the normal UI before `CodexUsageProvider` has trusted data.

## Acceptance Criteria

- With only Claude Code available, the menu bar behaves like the current app.
- With both available, the menu bar shows separate readings in the agreed format: `C: 24% X: 12%`.
- If Codex is signed out or unsupported, the menu bar does not show an `X: --` placeholder.
- If all Coding Agents are signed out and have no trusted last-known snapshot, the menu bar shows the existing neutral placeholder.
- Each popover section displays that agent's own sign-in, refresh/freshness, stale, unsupported, and error state.

## Comments
