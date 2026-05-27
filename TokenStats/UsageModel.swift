//
//  UsageModel.swift
//  TokenStats
//
//  The coordinator: wires the pure core (RefreshPolicy, AppStateReducer) to the
//  I/O shells (provider, auth, persistence). Holds the single AppState the UI
//  renders, and owns the refresh triggers — timer, wake, popover-open, manual.
//

import Foundation
import AppKit
import Observation

@MainActor
@Observable
final class UsageModel {
    private(set) var state: AppState = .signedOut
    /// Surfaces a login failure to the popover; nil when there's nothing to show.
    var loginError: String?
    /// True after the browser is opened, while we wait for the pasted code.
    private(set) var isAwaitingCode = false
    /// True while a refresh is in flight (drives a spinner on the refresh control).
    private(set) var isRefreshing = false

    private let auth: AuthSession
    private let lastKnown: LastKnownUsageStore
    private let provider: UsageProvider

    private var lastFetch: Date?
    private var consecutiveFailures = 0
    private var timerTask: Task<Void, Never>?
    private var wakeObserver: NSObjectProtocol?

    init(auth: AuthSession = AuthSession(),
         lastKnown: LastKnownUsageStore = LastKnownUsageStore()) {
        self.auth = auth
        self.lastKnown = lastKnown
        self.provider = ClaudeCodeUsageProvider(accessToken: { [auth] in
            try await auth.validAccessToken()
        })
    }

    /// Call once on launch: restore the last-known snapshot, observe wake, and
    /// kick an initial refresh.
    func start() {
        if let snapshot = lastKnown.load() {
            // Persisted data is old by definition — show it disclosed as stale.
            apply(.fetchSucceeded(snapshot))
            apply(.fetchFailed)
        }
        if !auth.isSignedIn {
            apply(.signedOut)
        }
        observeWake()
        Task { await refresh(trigger: .timer) }
    }

    // MARK: - Triggers

    func refreshOnPopoverOpen() { Task { await refresh(trigger: .popoverOpen) } }
    func refreshManually() { Task { await refresh(trigger: .manual) } }

    func signIn() {
        loginError = nil
        isAwaitingCode = true
        auth.beginLogin()
    }

    func submitPastedCode(_ code: String) {
        Task {
            do {
                try await auth.completeLogin(pastedCode: code)
                loginError = nil
                isAwaitingCode = false
                await refresh(trigger: .manual)
            } catch {
                loginError = "Sign-in failed. Check the code and try again."
            }
        }
    }

    func signOut() {
        auth.signOut()
        lastKnown.clear()
        lastFetch = nil
        consecutiveFailures = 0
        isAwaitingCode = false
        apply(.signedOut)
    }

    func quit() { NSApplication.shared.terminate(nil) }

    // MARK: - Core loop

    private func refresh(trigger: RefreshTrigger) async {
        let decision = RefreshPolicy.decide(
            trigger: trigger, lastFetch: lastFetch, now: Date(),
            consecutiveFailures: consecutiveFailures
        )
        guard decision.shouldFetch else {
            scheduleTimer(after: decision.nextInterval)
            return
        }
        guard auth.isSignedIn else {
            apply(.signedOut)
            return
        }

        apply(.loadingStarted)
        isRefreshing = true
        defer { isRefreshing = false }

        do {
            let windows = try await provider.fetchUsage()
            let snapshot = UsageSnapshot(windows: windows, fetchedAt: Date())
            lastKnown.save(snapshot)
            lastFetch = Date()
            consecutiveFailures = 0
            apply(.fetchSucceeded(snapshot))
        } catch {
            consecutiveFailures += 1
            apply(.fetchFailed)
        }

        scheduleTimer(after: RefreshPolicy.decide(
            trigger: .timer, lastFetch: lastFetch, now: Date(),
            consecutiveFailures: consecutiveFailures
        ).nextInterval)
    }

    private func apply(_ event: AppEvent) {
        state = AppStateReducer.reduce(state: state, event: event)
    }

    // MARK: - Timer & wake

    private func scheduleTimer(after interval: TimeInterval) {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(interval))
            guard !Task.isCancelled else { return }
            await self?.refresh(trigger: .timer)
        }
    }

    private func observeWake() {
        guard wakeObserver == nil else { return }
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in await self?.refresh(trigger: .wake) }
        }
    }
}
