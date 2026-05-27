//
//  LastKnownUsageStore.swift
//  TokenStats
//
//  UserDefaults persistence of the last snapshot, so launch shows something
//  meaningful immediately (disclosed as stale by its true age) instead of an
//  empty state (PRD).
//

import Foundation

struct LastKnownUsageStore {
    private let defaults: UserDefaults
    private let key = "lastKnownUsageSnapshot"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func save(_ snapshot: UsageSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: key)
    }

    func load() -> UsageSnapshot? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(UsageSnapshot.self, from: data)
    }

    func clear() {
        defaults.removeObject(forKey: key)
    }
}
