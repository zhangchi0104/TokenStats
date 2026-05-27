//
//  AppStateReducer.swift
//  TokenStats
//
//  Pure (state, event) -> state mapping for the UI state machine.
//

import Foundation

enum AppStateReducer {

    static func reduce(state: AppState, event: AppEvent) -> AppState {
        switch event {
        case .fetchSucceeded(let snapshot):
            return .fresh(snapshot)
        case .fetchFailed:
            // Keep showing the last-known snapshot, disclosed as stale. With no
            // snapshot there's nothing to disclose, so stay put.
            switch state {
            case .fresh(let snapshot), .staleDisclosed(let snapshot):
                return .staleDisclosed(snapshot)
            case .signedOut, .loading:
                return state
            }
        case .signedOut:
            return .signedOut
        case .loadingStarted:
            // Only show the bare loading state when we have nothing to display;
            // a refresh over existing data keeps that data visible.
            switch state {
            case .fresh, .staleDisclosed:
                return state
            case .signedOut, .loading:
                return .loading
            }
        }
    }
}
