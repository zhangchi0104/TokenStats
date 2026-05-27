//
//  UsageProvider.swift
//  TokenStats
//
//  The thin seam the rest of the app talks to. Returns a normalized list of
//  Usage Windows so the UI never depends on Claude Code specifics (PRD).
//  MVP has one conformer: ClaudeCodeUsageProvider.
//

import Foundation

protocol UsageProvider {
    /// Fetch the current Usage Windows, primary (5-hour) first.
    func fetchUsage() async throws -> [UsageWindow]
}

enum UsageError: Error {
    case notSignedIn
    case badResponse(status: Int)
}
