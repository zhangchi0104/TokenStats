# TokenStats

A macOS status bar app that shows how much of a coding agent's usage allowance has been consumed and when it resets. MVP supports Claude Code only.

## Language

**Usage Window**:
A rolling time period over which a coding agent meters usage against a quota. Claude Code has two: a ~5-hour window (the primary gauge) and a 7-day weekly window (secondary). The app's central concept — "how much have I used, and when does it reset." In the API these are `five_hour` and `seven_day` (see `docs/claude-code-integration.md`).
_Avoid_: Session (means a conversation, not a billing period), quota period.

> **Flagged ambiguity — "session limit":** Claude Code's own UI calls the 5-hour Usage Window the "session limit" and the weekly one the "weekly limit." We do **not** adopt "session limit," because **Session** here means a conversation. The 5-hour period is always a **Usage Window**.

**Limit**:
The maximum usage allowed within a Usage Window. Consumption is shown as a percentage of this.
_Avoid_: Cap, allowance (when referring to the metered ceiling specifically).

**Session**:
A single Claude Code conversation/process the user launched. NOT a billing period — that's a Usage Window.
_Avoid_: using "session" to mean the 5-hour reset period.

**Coding Agent**:
An AI coding tool whose usage TokenStats tracks. Each Coding Agent exposes one or more **Usage Windows** in a normalized shape (label, percent consumed, reset time), so the UI never depends on a specific agent. MVP = Claude Code only; the design anticipates others later.
_Avoid_: provider, vendor (note: "UsageProvider" is the code seam that adapts one Coding Agent — not a synonym for the agent itself).
