//
//  UsageSnapshotParser.swift
//  TokenStats
//
//  Pure: raw usage JSON (from the OAuth usage endpoint, see ADR-0001 and
//  docs/claude-code-integration.md) → normalized [UsageWindow].
//

import Foundation

enum UsageSnapshotParser {

    static func parse(_ data: Data) throws -> [UsageWindow] {
        let raw = try JSONDecoder().decode(RawSnapshot.self, from: data)
        return [
            raw.five_hour.map { $0.window(label: "5-hour") },
            raw.seven_day.map { $0.window(label: "Weekly") },
        ].compactMap { $0 }
    }

    private struct RawSnapshot: Decodable {
        let five_hour: RawWindow?
        let seven_day: RawWindow?

        enum CodingKeys: String, CodingKey {
            case five_hour, seven_day
        }

        init(from decoder: Decoder) throws {
            // A present-but-malformed block (e.g. missing resets_at) must not
            // sink the whole snapshot — decode each window independently.
            let container = try decoder.container(keyedBy: CodingKeys.self)
            five_hour = try? container.decodeIfPresent(RawWindow.self, forKey: .five_hour)
            seven_day = try? container.decodeIfPresent(RawWindow.self, forKey: .seven_day)
        }
    }

    private struct RawWindow: Decodable {
        let utilization: Double
        let resets_at: Double

        func window(label: String) -> UsageWindow {
            UsageWindow(
                label: label,
                percentConsumed: utilization * 100,
                resetAt: Date(timeIntervalSince1970: resets_at)
            )
        }
    }
}
