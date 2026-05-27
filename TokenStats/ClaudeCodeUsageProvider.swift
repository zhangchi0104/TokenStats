//
//  ClaudeCodeUsageProvider.swift
//  TokenStats
//
//  Sole UsageProvider for the MVP. Performs the authenticated GET against the
//  OAuth usage endpoint and delegates parsing to UsageSnapshotParser.
//  Endpoint is unofficial; see docs/claude-code-integration.md and ADR-0001.
//

import Foundation

struct ClaudeCodeUsageProvider: UsageProvider {
    static let usageEndpoint = URL(string: "https://api.anthropic.com/api/oauth/usage")!

    var session: URLSession = .shared
    /// Supplies a valid bearer token, refreshing silently if needed.
    let accessToken: () async throws -> String

    func fetchUsage() async throws -> [UsageWindow] {
        var request = URLRequest(url: Self.usageEndpoint)
        request.setValue("Bearer \(try await accessToken())", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw UsageError.badResponse(status: -1)
        }
        guard http.statusCode == 200 else {
            throw UsageError.badResponse(status: http.statusCode)
        }
        return try UsageSnapshotParser.parse(data)
    }
}
