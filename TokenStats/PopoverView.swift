//
//  PopoverView.swift
//  TokenStats
//
//  The popover anchored to the menu-bar item: both Usage Windows in detail,
//  a last-updated / staleness line, manual refresh, and a sign-in / Quit
//  footer. All copy follows the glossary (Usage Window, never "session").
//

import SwiftUI

struct PopoverView: View {
    @Bindable var model: UsageModel
    @State private var pastedCode = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            switch model.state {
            case .signedOut:
                signedOut
            case .loading:
                ProgressView("Loading usage…")
                    .frame(maxWidth: .infinity)
            case .fresh(let snapshot):
                windows(snapshot)
                statusLine(text: "Updated \(UsageFormatting.relativeAge(of: snapshot.fetchedAt))",
                           isStale: false)
                signedInFooter
            case .staleDisclosed(let snapshot):
                windows(snapshot)
                statusLine(text: "Couldn't refresh · last updated \(UsageFormatting.relativeAge(of: snapshot.fetchedAt))",
                           isStale: true)
                signedInFooter
            }
        }
        .padding(14)
        .frame(width: 280)
    }

    // MARK: - Signed out

    private var signedOut: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TokenStats")
                .font(.headline)
            Text("Sign in to Claude Code to see your Usage Windows.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button(model.isAwaitingCode ? "Re-open browser" : "Sign in to Claude Code") {
                model.signIn()
            }

            if model.isAwaitingCode {
                Text("Approve in your browser, then paste the code here:")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    TextField("Paste code", text: $pastedCode)
                        .textFieldStyle(.roundedBorder)
                    Button("Submit") {
                        model.submitPastedCode(pastedCode)
                        pastedCode = ""
                    }
                    .disabled(pastedCode.isEmpty)
                }
            }

            if let error = model.loginError {
                Text(error).font(.caption).foregroundStyle(.red)
            }

            Divider()
            Button("Quit TokenStats") { model.quit() }
        }
    }

    // MARK: - Signed in

    private func windows(_ snapshot: UsageSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(snapshot.windows.enumerated()), id: \.offset) { _, window in
                WindowRow(window: window)
            }
        }
    }

    private func statusLine(text: String, isStale: Bool) -> some View {
        HStack(spacing: 6) {
            if isStale {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.secondary)
            }
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var signedInFooter: some View {
        VStack(spacing: 10) {
            Divider()
            HStack {
                Button {
                    model.refreshManually()
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(model.isRefreshing)

                Spacer()

                Menu("Account") {
                    Button("Sign out", action: model.signOut)
                    Button("Quit TokenStats", action: model.quit)
                }
                .fixedSize()
            }
        }
    }
}

/// One Usage Window: label, percent, a bar, and a reset countdown.
private struct WindowRow: View {
    let window: UsageWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(window.label).font(.subheadline.weight(.medium))
                Spacer()
                Text(UsageFormatting.percentText(window.percentConsumed))
                    .font(.subheadline.monospacedDigit())
            }
            ProgressView(value: min(max(window.percentConsumed, 0), 100), total: 100)
                .tint(.primary)
            HStack {
                Text(UsageFormatting.countdown(to: window.resetAt))
                Spacer()
                Text(UsageFormatting.absoluteTime(window.resetAt))
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
    }
}
