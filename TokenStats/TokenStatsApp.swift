//
//  TokenStatsApp.swift
//  TokenStats
//
//  Menu-bar-only app (LSUIElement, set in the generated Info.plist — no Dock
//  icon). The label shows the 5-hour Usage Window percent; clicking opens the
//  popover anchored to it.
//

import SwiftUI

@main
struct TokenStatsApp: App {
    private let model = UsageModel()

    init() {
        model.start()
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView(model: model)
                .onAppear { model.refreshOnPopoverOpen() }
        } label: {
            // Monochrome icon + 5-hour percent — no threshold colors (PRD).
            Image(systemName: "gauge.with.dots.needle.33percent")
            Text(UsageFormatting.menuBarText(for: model.state))
        }
        .menuBarExtraStyle(.window)
    }
}
