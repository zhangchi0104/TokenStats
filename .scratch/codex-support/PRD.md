# PRD: TokenStats Codex Support

Status: ready-for-agent

## Problem Statement

As a TokenStats user, I can currently see Claude Code usage at a glance, but I cannot see Codex usage with the same trust level. I want Codex to become another tracked **Coding Agent** without TokenStats showing estimates, touching Codex's own credentials, generating usage just to measure usage, or collapsing Claude Code and Codex into one misleading number.

## Solution

TokenStats will add Codex support behind the same trust bar as Claude Code. First, a human-owned discovery step will confirm whether the stock official Codex CLI exposes an authoritative, safe-to-poll usage source. Only after that evidence exists will the app refactor from a Claude-only model into a per-**Coding Agent** model, implement Codex auth and usage fetching from the confirmed contract, and show Claude Code and Codex as separate sections and compact menu-bar readings.

From the user's perspective, Claude Code continues to work exactly as it does today. Once Codex is supported and signed in, the menu bar can show separate primary **Usage Window** percentages side by side, for example `C: 24% X: 12%`. The popover shows separate Claude Code and Codex sections with each agent's own sign-in, freshness, stale, refresh, error, and unsupported state.

## User Stories

1. As a TokenStats user, I want Codex support to be based on authoritative data, so that I can trust the number in the menu bar.
2. As a TokenStats user, I want TokenStats to avoid Codex estimates, so that I am not misled by guessed usage.
3. As a TokenStats user, I want TokenStats to avoid generic OpenAI API billing data, so that Codex usage is not confused with unrelated spend.
4. As a TokenStats user, I want TokenStats to avoid generic ChatGPT usage data, so that the Codex section reflects Codex rather than a different product surface.
5. As a TokenStats user, I want TokenStats to verify Codex usage behavior against the stock official Codex CLI, so that implementation does not depend on a customized local build.
6. As a TokenStats user, I want discovery evidence to be redacted, so that tokens, cookies, auth codes, and prompt content are not stored in the repo.
7. As a TokenStats user, I want Codex to stay out of the normal usage UI until its source is confirmed, so that an empty Codex row does not imply support that does not exist.
8. As a TokenStats user, I want TokenStats to avoid creating meaningful Codex usage just to measure Codex usage, so that measurement does not consume the allowance being measured.
9. As a TokenStats user, I want a synthetic Codex request to be allowed only if discovery proves it is read-only and no-op, so that any polling source is safe.
10. As a TokenStats user, I want Claude Code behavior to remain unchanged during the multi-agent refactor, so that adding Codex does not break the app I already use.
11. As a TokenStats user, I want Claude Code and Codex credentials to be isolated, so that refreshing one cannot break the other.
12. As a TokenStats user, I want TokenStats to perform its own Codex login, so that it never reuses or mutates Codex's stored credentials.
13. As a TokenStats user, I want Codex sign-in to be separate from Claude Code sign-in, so that each Coding Agent can be managed independently.
14. As a TokenStats user, I want to sign out of Codex without signing out of Claude Code, so that I can stop tracking one Coding Agent without disturbing the other.
15. As a TokenStats user, I want signing out of a Coding Agent to clear that agent's last-known usage, so that old usage is not shown after explicit sign-out.
16. As a TokenStats user, I want Claude Code to remain visible when Codex is signed out or unsupported, so that one agent's state does not hide another's usage.
17. As a TokenStats user, I want Codex to have its own stale and error state, so that Codex failures do not make Claude Code look stale.
18. As a TokenStats user, I want Claude Code to have its own stale and error state, so that Claude Code failures do not make Codex look stale.
19. As a TokenStats user, I want each Coding Agent to refresh independently, so that one agent's backoff does not slow another agent's updates.
20. As a TokenStats user, I want one app-level scheduler to coordinate refresh triggers, so that the app does not create unnecessary timer complexity.
21. As a TokenStats user, I want wake, popover-open, timer, and manual refresh behavior to continue working, so that usage stays current without extra effort.
22. As a TokenStats user, I want each Coding Agent section to have its own refresh button, so that I can retry one failed agent without disturbing another.
23. As a TokenStats user, I want a global refresh option if it fits the UI, so that I can update all signed-in agents at once.
24. As a TokenStats user, I want the menu bar to show separate Claude Code and Codex readings, so that their unrelated Limits are not combined.
25. As a TokenStats user, I want the menu bar to use compact labels, so that the app remains readable in a crowded menu bar.
26. As a TokenStats user, I want the menu bar format to be `C: 24% X: 12%` when both agents have trusted data, so that each reading is clearly tied to a Coding Agent.
27. As a TokenStats user, I want the menu bar to show only available trusted readings, so that it does not waste space on `X: --`.
28. As a TokenStats user, I want the current Claude-only menu-bar display preserved before Codex is real, so that the app does not change prematurely.
29. As a TokenStats user, I want an all-signed-out state to show the existing neutral placeholder, so that the menu bar stays uncluttered.
30. As a TokenStats user, I want stale percentages to remain in the menu bar, so that transient failures do not blank useful last-known usage.
31. As a TokenStats user, I want stale state disclosed inside the relevant popover section, so that I know which agent's number is old.
32. As a TokenStats user, I want the popover to show separate Claude Code and Codex sections, so that account and freshness state are not mixed.
33. As a TokenStats user, I want the popover order to be fixed as Claude Code first and Codex second, so that the UI does not jump around.
34. As a TokenStats user, I want full names in the popover, so that `C` and `X` do not become unclear product names.
35. As a TokenStats user, I want the Codex primary action to say "Sign in to Codex", so that the action matches the Coding Agent I am tracking.
36. As a TokenStats user, I want secondary Codex auth copy to mention ChatGPT/OpenAI only if discovery confirms that identity, so that authentication details are factual but not confusing.
37. As a TokenStats user, I want Codex to map to **Usage Window** only if the data has trusted consumption and reset timing, so that the domain language stays accurate.
38. As a TokenStats user, I want Codex support to work even if Codex exposes only one trusted Usage Window, so that lack of a secondary window does not block useful support.
39. As a TokenStats user, I want secondary or weekly windows to appear in the popover rather than the compact menu-bar number, so that the menu-bar percentage has one stable meaning.
40. As a TokenStats user, I want the app name to remain TokenStats, so that adding Codex does not create unnecessary branding churn.

## Implementation Decisions

- Discovery is the first phase. The discovery output must record the stock Codex CLI version, capture date, action performed, redacted usage-relevant request and response details, token refresh behavior, safety-to-poll conclusion, and whether the data maps to TokenStats Usage Windows.
- Discovery is human-owned because it depends on the user's authenticated local Codex setup and traffic capture. Follow-up implementation issues remain blocked until the discovery evidence exists.
- TokenStats must not reuse, refresh, or mutate Codex's stored credentials. Codex uses TokenStats' own isolated OAuth identity once discovery confirms the required parameters.
- Codex should not appear as a supported Coding Agent in the normal usage UI until an authoritative usage source is confirmed.
- TokenStats must not create meaningful Codex usage to measure Codex usage. A synthetic request is acceptable only if discovery proves it is read-only/no-op and does not consume meaningful quota or mutate conversation state.
- Usage Window mapping must be earned. If Codex exposes rolling consumption and reset timing, map it to Usage Windows. If it exposes materially different data, introduce a separate domain term before implementation.
- Implement a `CodingAgent`-level abstraction after discovery succeeds. It owns stable identity, display name, compact menu label, auth session, usage provider, current state, refresh metadata, and persistence identity.
- Keep `UsageProvider` as the narrow deep module for fetching Usage Windows for one Coding Agent. Do not overload provider to mean the Coding Agent itself.
- Refactor the current global app state into per-agent state. Each Coding Agent has its own signed-out, loading, fresh, stale, unsupported, and error state.
- Use one app-level scheduler for timer, wake, and popover-open triggers, but evaluate refresh policy separately per Coding Agent.
- Persist last-known usage per stable Coding Agent ID, such as `claudeCode` and `codex`. Do not persist one combined snapshot and do not key persistence by display labels.
- Store OAuth tokens in separate entries per stable Coding Agent identity. A shared token-store implementation is acceptable, but token entries must not overwrite each other.
- Signing out of one Coding Agent clears only that agent's token entry and last-known snapshot.
- Preserve Claude Code behavior exactly through the multi-agent refactor: auth flow, parser behavior, refresh triggers, stale disclosure, signed-out behavior, and current Claude-only menu-bar output.
- When both agents have trusted data, the menu bar shows side-by-side readings like `C: 24% X: 12%`. These are separate primary Usage Window percentages, never an aggregate.
- If only one trusted reading is available, the menu bar shows only that reading. If no trusted signed-in or last-known snapshot exists, the menu bar shows the existing neutral placeholder.
- Use `C` and `X` only in the menu bar. Use full names, Claude Code and Codex, in the popover, auth copy, errors, docs, and tests.
- The popover uses fixed Coding Agent order: Claude Code first, Codex second. Do not sort by usage, freshness, availability, or sign-in state.
- The first Codex release shows only primary and secondary Usage Window equivalents. Extra model-tier, plan-specific, overage, or other fields stay documented but out of the UI.
- The stable implementation chain is: confirm authoritative Codex usage source, refactor to multi-agent state without changing Claude Code behavior, implement Codex auth/provider from confirmed discovery, then add Codex UI sections and compact menu-bar output.

## Testing Decisions

- Tests should verify external behavior through public module interfaces, not private implementation details.
- The first testable deep module should be menu-bar summary formatting for multiple Coding Agents. It should prove that a Claude-only state preserves today's output and that two trusted primary windows render as separate compact readings.
- The per-agent state reducer should be tested as a deep module. Tests should verify that fetch success, fetch failure, loading, sign-out, stale disclosure, and unsupported states affect only the targeted Coding Agent.
- Refresh policy should remain a pure decision module. Existing tests cover trigger and backoff behavior; new tests should verify that decisions are evaluated per Coding Agent and that one agent's failure count does not affect another.
- Last-known usage persistence should be tested through its public save/load/clear interface using isolated test defaults. Tests should verify per-agent isolation and targeted clearing.
- Token persistence should be designed for per-agent isolation, but direct Keychain tests should be limited or avoided unless the interface can be tested reliably without depending on the user's real keychain.
- Codex usage parsing should not be tested until discovery provides a confirmed response or header shape. Once confirmed, parser tests should use redacted representative payloads.
- UI behavior should be covered mostly through pure formatting/state modules rather than brittle SwiftUI structure tests.
- Prior art exists in the current Swift Testing tests for usage parsing, refresh policy, and app state reduction. Continue using Swift Testing rather than XCTest for new unit and integration-style tests.
- TDD should proceed vertically: one behavior test, minimal implementation, then the next behavior. Do not write all multi-agent tests upfront.

## Out of Scope

- Multiple accounts per Coding Agent.
- Dedicated settings UI for enabling or disabling individual Coding Agents.
- Notifications, alerts, or threshold warnings for high usage.
- Historical charts, trends, or usage analytics.
- OpenAI API billing, spend, or generic ChatGPT usage that is not Codex Usage Window data.
- Showing model-tier, plan-specific, overage, or other extra Codex fields in the first Codex UI.
- Aggregating Claude Code and Codex usage into one percentage.
- Showing Codex in the normal usage UI before a trusted Codex source is confirmed.
- Reusing, refreshing, or mutating Codex's stored credentials.
- Machine-specific traffic-capture commands in project docs unless they become a repeatable project process.

## Further Notes

- Existing ADRs require independent OAuth identity and credential isolation for both Claude Code and Codex.
- The Codex integration reference is intentionally a discovery landing zone, not an implementation contract, until evidence is captured.
- The current local issue chain separates human-owned discovery from later agent-owned implementation. Downstream issues should stay blocked until discovery either confirms a safe authoritative source or records that Codex support is not feasible.
- The app remains TokenStats. Codex support expands the tracked Coding Agents; it does not rename the product.

## Implementation Issues

1. `issues/01-confirm-authoritative-codex-usage-source.md`
2. `issues/02-refactor-to-multi-agent-state.md`
3. `issues/03-implement-codex-auth-and-provider.md`
4. `issues/04-add-codex-ui-sections-and-menu-bar-output.md`
