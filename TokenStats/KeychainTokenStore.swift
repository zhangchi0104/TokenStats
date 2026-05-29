//
//  KeychainTokenStore.swift
//  TokenStats
//
//  Thin I/O wrapper that stores TokenStats' OWN OAuth tokens in its OWN
//  keychain item — never Claude Code's (ADR-0001). One JSON-encoded generic
//  password item.
//
//  Uses the legacy keychain, whose per-item ACL is keyed to the creating app's
//  code-signing Designated Requirement. Because the app is team-signed (Apple
//  Development locally, Developer ID for distribution) rather than ad-hoc ("-"),
//  that requirement is bundle-id/cert based and stable across rebuilds — so the
//  user is prompted at most once ("Always Allow") and never again, in dev or
//  release. (The prompt-free data-protection keychain would need an
//  application-identifier / keychain-access-groups entitlement, which requires
//  a provisioning profile this project isn't set up with; SecItemAdd would
//  otherwise fail with errSecMissingEntitlement.) AuthSession also caches the
//  token in memory, so we touch the keychain at most once per launch.
//

import Foundation

struct KeychainTokenStore {
    private let service = "dev.otakuma.TokenStats.oauth"
    private let account: String

    /// One keychain item per account so Coding Agents' tokens never overwrite
    /// each other. Claude Code keeps the original "default" account for
    /// backward compatibility with already-stored tokens.
    init(account: String = "default") {
        self.account = account
    }

    func save(_ tokens: OAuthTokens) throws {
        let data = try JSONEncoder().encode(tokens)
        var query = baseQuery
        SecItemDelete(query as CFDictionary)
        query[kSecValueData as String] = data
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw KeychainError.status(status) }
    }

    func load() -> OAuthTokens? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(OAuthTokens.self, from: data)
    }

    func clear() {
        SecItemDelete(baseQuery as CFDictionary)
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }

    enum KeychainError: Error { case status(OSStatus) }
}
