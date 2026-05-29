import Foundation
import Security

/// Tiny Keychain wrapper for string values.
/// Replaces `expo-secure-store` from the RN app.
///
/// Keys used by the app:
///   - "mydms_session"  → the PHPSESSID cookie value
///   - "user_profile"   → JSON-encoded StoredUser
enum Keychain {
    enum Error: Swift.Error {
        case unexpectedStatus(OSStatus)
        case encodingFailed
    }

    private static let service: String = Bundle.main.bundleIdentifier ?? "com.mantap.seeddms"

    static func set(_ value: String, for key: String) throws {
        guard let data = value.data(using: .utf8) else { throw Error.encodingFailed }

        let baseQuery: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]

        // Delete any existing item for this key first (simpler than SecItemUpdate).
        SecItemDelete(baseQuery as CFDictionary)

        var addQuery = baseQuery
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else { throw Error.unexpectedStatus(status) }
    }

    static func get(_ key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne,
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete(_ key: String) {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
        ]
        SecItemDelete(query as CFDictionary)
    }
}
