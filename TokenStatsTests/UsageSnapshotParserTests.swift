//
//  UsageSnapshotParserTests.swift
//  TokenStatsTests
//

import Testing
import Foundation
@testable import TokenStats

struct UsageSnapshotParserTests {

    @Test func parsesFiveHourWindow() throws {
        let json = Data("""
        { "five_hour": { "utilization": 0.42, "resets_at": 1716800000 } }
        """.utf8)

        let windows = try UsageSnapshotParser.parse(json)

        #expect(windows.count == 1)
        let window = try #require(windows.first)
        #expect(window.percentConsumed == 42)
        #expect(window.resetAt == Date(timeIntervalSince1970: 1716800000))
    }

    @Test func parsesBothWindowsWithPrimaryFirst() throws {
        let json = Data("""
        {
          "five_hour": { "utilization": 0.42, "resets_at": 1716800000 },
          "seven_day": { "utilization": 0.18, "resets_at": 1717200000 }
        }
        """.utf8)

        let windows = try UsageSnapshotParser.parse(json)

        #expect(windows.count == 2)
        #expect(windows[0].label == "5-hour")
        #expect(windows[0].percentConsumed == 42)
        #expect(windows[1].label == "Weekly")
        #expect(windows[1].percentConsumed == 18)
        #expect(windows[1].resetAt == Date(timeIntervalSince1970: 1717200000))
    }

    @Test func returnsOnlyWeeklyWhenFiveHourAbsent() throws {
        let json = Data("""
        { "seven_day": { "utilization": 0.18, "resets_at": 1717200000 } }
        """.utf8)

        let windows = try UsageSnapshotParser.parse(json)

        #expect(windows.map(\.label) == ["Weekly"])
    }

    @Test func returnsEmptyWhenNoKnownWindows() throws {
        let json = Data(#"{ "overage": { "utilization": 0.1 } }"#.utf8)

        let windows = try UsageSnapshotParser.parse(json)

        #expect(windows.isEmpty)
    }

    @Test func dropsMalformedWindowButKeepsValidOnes() throws {
        // five_hour is present but missing resets_at — a broken block must not
        // sink the whole snapshot.
        let json = Data("""
        {
          "five_hour": { "utilization": 0.42 },
          "seven_day": { "utilization": 0.18, "resets_at": 1717200000 }
        }
        """.utf8)

        let windows = try UsageSnapshotParser.parse(json)

        #expect(windows.map(\.label) == ["Weekly"])
    }

    @Test func throwsOnUnparseablePayload() {
        let json = Data("not json at all".utf8)

        #expect(throws: (any Error).self) {
            try UsageSnapshotParser.parse(json)
        }
    }
}
