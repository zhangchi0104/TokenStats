//
//  UsageWindow.swift
//  TokenStats
//
//  A normalized, agent-agnostic view of one rolling metering period.
//  See CONTEXT.md ("Usage Window") — the UI depends only on this shape,
//  never on Claude Code specifics. Order conveys primacy: the primary
//  (5-hour) window comes first.
//

import Foundation

struct UsageWindow: Equatable, Codable {
    /// Human-facing name for the window, e.g. "5-hour" or "Weekly".
    let label: String
    /// Fraction of the Limit consumed, expressed 0–100.
    let percentConsumed: Double
    /// When this window's usage resets.
    let resetAt: Date
}
