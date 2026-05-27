//
//  AuthSession.swift
//  TokenStats
//
//  Owns TokenStats' independent OAuth identity (ADR-0001): runs the
//  paste-the-code login, persists tokens to the keychain, and hands out a
//  valid access token, refreshing silently on expiry.
//

import Foundation

final class AuthSession {
    private let store: KeychainTokenStore
    private let client: OAuthClient

    /// PKCE + state for an in-flight login; cleared once the code is exchanged.
    private var pending: (pkce: PKCE, state: String)?

    init(store: KeychainTokenStore = KeychainTokenStore(), client: OAuthClient = OAuthClient()) {
        self.store = store
        self.client = client
    }

    var isSignedIn: Bool { store.load() != nil }

    /// Open the browser for the user to approve; they'll paste back a code.
    func beginLogin() {
        let pkce = OAuthFlow.makePKCE()
        let state = OAuthFlow.makeState()
        pending = (pkce, state)
        client.openAuthorizePage(pkce: pkce, state: state)
    }

    /// Exchange the pasted `code#state` for tokens and store them.
    func completeLogin(pastedCode: String) async throws {
        guard let pending else { throw UsageError.notSignedIn }
        let (code, _) = OAuthFlow.splitPastedCode(pastedCode)
        let tokens = try await client.exchangeCode(code, verifier: pending.pkce.verifier, state: pending.state)
        try store.save(tokens)
        self.pending = nil
    }

    func signOut() {
        store.clear()
        pending = nil
    }

    /// A valid bearer token, refreshing first if the stored one has expired.
    func validAccessToken() async throws -> String {
        guard var tokens = store.load() else { throw UsageError.notSignedIn }
        if tokens.isExpired {
            tokens = try await client.refresh(refreshToken: tokens.refreshToken)
            try store.save(tokens)
        }
        return tokens.accessToken
    }
}
